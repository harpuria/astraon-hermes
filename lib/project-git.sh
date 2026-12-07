#!/bin/bash
# Astraon Ai Game Studio: 프로젝트 폴더 하나 = Git 저장소 하나 (브랜치 dev, main은 PR로만).
#   기획서·아트·사운드·결정 기록과 게임 코드(04_build/game)가 한 저장소에 들어간다.
#   engineer는 04_build/game만 커밋하고 카드가 끝나면 문서 스냅샷을 커밋한다.
#   푸시·PR·머지는 Discord에서 대표가 말하면 Producer가 한다 ("푸시해줘", "PR 올려줘", "머지해줘").
#
# 사용법:
#   ./astraon git setup <project> | --all [--dry-run]
#       .gitignore 맞추기 + 저장소가 없으면 git init (브랜치 dev)
#       예전 구조(04_build/game에 따로 .git)면 migrate가 필요하다고 알려 준다
#   ./astraon git migrate <project> [-y]
#       예전 구조를 저장소 하나로 합친다. 게임 저장소의 커밋 기록은 그대로 보존한다.
#       봇이 그 프로젝트 카드를 돌리고 있지 않을 때 실행한다.
#   <project>는 ~/Workspace 아래 폴더 이름이나 절대 경로.
set -uo pipefail

WS="$HOME/Workspace"
usage() { sed -n '2,15p' "$0"; }
CMD="${1:-}"; case "$CMD" in setup|migrate) shift ;; -h|--help) usage; exit 0 ;; *) usage; exit 1 ;; esac

DRY=0; YES=0; TARGETS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1; shift ;;
    -y|--yes) YES=1; shift ;;
    --all) [ "$CMD" = migrate ] && { echo "migrate는 프로젝트 하나씩 합니다" >&2; exit 1; }
           for d in "$WS"/*/; do d="${d%/}"; [ "$(basename "$d")" = "_studio" ] && continue; [ -f "$d/00_project.md" ] && TARGETS+=("$d"); done; shift ;;
    -*) echo "알 수 없는 옵션: $1" >&2; exit 1 ;;
    /*) TARGETS+=("${1%/}"); shift ;;
    *) TARGETS+=("$WS/${1%/}"); shift ;;
  esac
done
[ ${#TARGETS[@]} -eq 0 ] && { echo "대상 프로젝트가 없습니다"; usage; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git이 없습니다 (xcode-select --install)"; exit 1; }

# 프로젝트 저장소 .gitignore (producer-projects 스킬의 "New project" 4단계와 같은 내용)
read -r -d '' PROJECT_LINES <<'EOF'
# Astraon 프로젝트 저장소 (프로젝트 폴더 하나 = 저장소 하나, 게임 코드 포함)
# 게임 폴더의 빌드·검증 산출물은 04_build/game/.gitignore가 뺀다
/04_build/qa_worktree/
/02_design/assets/game/raw/
/05_playlogs/*.jsonl
/00_inbox/**/*.mp4
/00_inbox/**/*.mov
# macOS·편집기
.DS_Store
._*
*.swp
.vscode/
.idea/
# 비밀 정보
.env
.env.*
!.env.example
*.key
*.pem
*.p8
*.p12
*.keystore
*.jks
*.mobileprovision
EOF

# 게임 폴더 .gitignore에 더하는 줄 (bootstrap-game-from-template 스킬과 같은 내용)
read -r -d '' GAME_LINES <<'EOF'
# Astraon 스튜디오
.cli/
qa/builds/
qa/verify/
qa/playlogs/*.jsonl
.DS_Store
.env
*.key
*.keystore
*.jks
*.p12
*.mobileprovision
EOF

merge() { # $1 파일, $2 줄 목록, $3 이름 — 빠진 줄만 덧붙인다
  local f="$1" lines="$2" name="$3" missing=() l
  while IFS= read -r l; do
    [ -z "$l" ] && continue
    case "$l" in \#*) continue;; esac
    [ -f "$f" ] && grep -qxF -- "$l" "$f" && continue
    missing+=("$l")
  done <<< "$lines"
  if [ ${#missing[@]} -eq 0 ]; then echo "  ✓ $name: 이미 맞음"; return; fi
  echo "  + $name: ${#missing[@]}줄 추가 (${missing[*]})"
  [ "$DRY" = 1 ] && return
  if [ ! -f "$f" ]; then printf '%s\n' "$lines" > "$f"; return; fi
  [ -n "$(tail -c1 "$f")" ] && echo >> "$f"
  { echo; echo "# Astraon 스튜디오 기본 (project-git.sh)"; printf '%s\n' "${missing[@]}"; } >> "$f"
}

drop_line() { # $1 파일, $2 줄 — 예전 구조용 줄을 뺀다
  [ -f "$1" ] && grep -qxF -- "$2" "$1" || return 0
  echo "  - $(basename "$1"): '$2' 줄 제거 (게임 코드도 이 저장소에 들어감)"
  [ "$DRY" = 1 ] && return
  grep -vxF -- "$2" "$1" > "$1.tmp" && mv "$1.tmp" "$1"
}

ensure_dev() { # $1 저장소 — 브랜치를 dev로
  local P="$1" br; br="$(git -C "$P" branch --show-current 2>/dev/null)"
  [ "$br" = dev ] && return
  if ! git -C "$P" rev-parse -q --verify HEAD >/dev/null; then
    [ "$DRY" = 1 ] || git -C "$P" symbolic-ref HEAD refs/heads/dev
    echo "  + 브랜치: dev (아직 커밋 없음)"
  elif git -C "$P" rev-parse -q --verify refs/heads/dev >/dev/null; then
    echo "  ! $(basename "$P") 저장소가 '$br' 브랜치에 있어요. 돌고 있는 카드가 없을 때 Mac 터미널에서: git -C \"$P\" switch dev"
  else
    [ "$DRY" = 1 ] || git -C "$P" switch -q -c dev
    echo "  + 브랜치: '$br'에서 dev를 만들고 전환"
  fi
}

report() { # $1 프로젝트
  local P="$1"
  [ -d "$P/.git" ] || return
  if [ -z "$(git -C "$P" remote 2>/dev/null)" ]; then echo "  · 원격 없음 — Discord에서 '저장소 연결해줘 <주소>' 또는 '저장소 만들어줘'"; fi
  local big; big="$(cd "$P" && find . -path ./.git -prune -o -path ./04_build/qa_worktree -prune -o -type f -size +50M -print 2>/dev/null | git check-ignore --stdin -v -n 2>/dev/null | awk -F'\t' '$1=="::"{print $2}')"
  local tr; tr="$(git -C "$P" ls-files -- 04_build/game/qa/builds 04_build/game/qa/verify 04_build/game/.cli 04_build/game/node_modules 04_build/game/.godot | wc -l | tr -d ' ')"
  [ "$tr" -gt 0 ] && echo "  ! 빌드·검증 산출물 ${tr}개가 커밋되어 있습니다. 한 번만: cd \"$P\" && git ls-files -z -- 04_build/game/qa/builds 04_build/game/qa/verify 04_build/game/.cli 04_build/game/node_modules 04_build/game/.godot | xargs -0 git rm -q --cached && git commit -m 'chore: 산출물 추적 해제'"
  [ -n "$big" ] && { echo "  ! 50MB 넘는 파일 (GitHub는 100MB 초과를 받지 않음. Git LFS를 쓰거나 .gitignore에 추가):"; printf '%s\n' "$big" | sed 's/^/      /'; }
  return 0
}

setup_one() {
  local P="$1" G="$1/04_build/game"
  if [ -d "$G/.git" ]; then
    echo "  ! 예전 구조: 게임 폴더에 따로 Git이 있습니다 → ./astraon git migrate $(basename "$P")"
    merge "$G/.gitignore" "$GAME_LINES" "게임 .gitignore"
    if [ "$DRY" = 0 ] && [ -n "$(git -C "$G" status --porcelain -- .gitignore)" ]; then git -C "$G" add -- .gitignore && git -C "$G" commit -q -m "chore: 스튜디오 .gitignore 줄 추가" -- .gitignore && echo "  + 게임: .gitignore만 따로 커밋"; fi
    merge "$P/.gitignore" "$PROJECT_LINES" "프로젝트 .gitignore"
    grep -qxF "/04_build/" "$P/.gitignore" 2>/dev/null || { [ "$DRY" = 1 ] || echo "/04_build/" >> "$P/.gitignore"; echo "  + 합치기 전까지 /04_build/ 제외 유지"; }
    report "$P"; return
  fi
  drop_line "$P/.gitignore" "/04_build/"
  merge "$P/.gitignore" "$PROJECT_LINES" "프로젝트 .gitignore"
  [ -d "$G" ] && merge "$G/.gitignore" "$GAME_LINES" "게임 .gitignore"
  if [ ! -d "$P/.git" ]; then
    if [ "$DRY" = 1 ]; then echo "  + git init (브랜치 dev) 예정"; else git -C "$P" init -q -b dev && echo "  + git init 완료 (브랜치 dev)"; fi
  else
    echo "  ✓ 저장소 있음"; ensure_dev "$P"
  fi
  report "$P"
}

migrate_one() {
  local P="$1" G="$1/04_build/game" slug; slug="$(basename "$1")"
  [ -d "$G/.git" ] || { echo "  ✓ 이미 저장소 하나 구조입니다 (setup만 하면 됨)"; setup_one "$P"; return; }
  [ -f "$G/.git" ] && { echo "  ! $G/.git 이 파일입니다(서브모듈·worktree). 직접 확인이 필요합니다"; return 1; }
  [ -n "$(git -C "$G" status --porcelain -- . ':(exclude).gitignore')" ] && { echo "  ! 게임 저장소에 커밋 안 된 변경이 있습니다. engineer 카드가 끝난 뒤 다시 실행하세요"; git -C "$G" status --short | head -n 10 | sed 's/^/      /'; return 1; }
  if command -v hermes >/dev/null 2>&1; then
    local run; run="$(hermes kanban list --status running --json 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
d = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
for t in d:
    if t.get("status", "running") == "running":
        print(t.get("tenant") or "", t.get("title") or "")' 2>/dev/null)" || run="$(hermes kanban list --status running 2>/dev/null || true)"
    if printf '%s\n' "$run" | grep -qE -- "(^|[[:space:]])${slug}([[:space:]]|$)"; then
      echo "  ! 이 프로젝트 카드가 running입니다. 끝난 뒤 다시 실행하세요"; return 1
    fi
  fi
  local GBR; GBR="$(git -C "$G" branch --show-current)"; [ -n "$GBR" ] || { echo "  ! 게임 저장소가 브랜치에 있지 않습니다(detached)"; return 1; }
  local GREMOTE; GREMOTE="$(git -C "$G" remote get-url origin 2>/dev/null || true)"
  echo "  게임 저장소: 브랜치 $GBR, 커밋 $(git -C "$G" rev-list --count HEAD)개${GREMOTE:+, 원격 $GREMOTE}"
  [ -d "$P/04_build/qa_worktree" ] && git -C "$G" worktree list --porcelain | grep -q "qa_worktree" && { echo "  ! 검증용 worktree가 남아 있습니다. ./astraon clean $slug 로 먼저 정리하세요"; return 1; }
  if [ "$YES" = 0 ]; then read -r -p "  저장소 하나로 합칠까요? (게임 기록은 보존, 예전 .git은 _studio/backup에 보관) [y/N] " a; case "$a" in y|Y|yes) ;; *) echo "  취소"; return 0;; esac; fi

  local TS OLD BK; TS="$(date '+%Y%m%d-%H%M%S')"; OLD="$WS/.astraon-migrate-$slug-$TS"; BK="$WS/_studio/backup/$slug-game-git-$TS"
  # 1) 프로젝트 저장소와 .gitignore
  drop_line "$P/.gitignore" "/04_build/"
  merge "$P/.gitignore" "$PROJECT_LINES" "프로젝트 .gitignore"
  merge "$G/.gitignore" "$GAME_LINES" "게임 .gitignore"
  if [ -n "$(git -C "$G" status --porcelain -- .gitignore)" ]; then git -C "$G" add -- .gitignore && git -C "$G" commit -q -m "chore: 스튜디오 .gitignore 줄 추가" -- .gitignore; fi
  [ -d "$P/.git" ] || git -C "$P" init -q -b dev
  ensure_dev "$P"
  [ "$(git -C "$P" branch --show-current)" = dev ] || { echo "  ! 프로젝트 저장소를 dev로 맞추지 못했습니다"; return 1; }
  # 2) 문서 먼저 커밋 (게임 폴더 제외)
  git -C "$P" add -A -- . ':(exclude)04_build/game'
  git -C "$P" diff --cached --quiet -- . ':(exclude)04_build/game' || git -C "$P" commit -q -m "docs: 저장소 하나로 합치기 전 문서" -- . ':(exclude)04_build/game' || { echo "  ! 커밋 실패 (git config --global user.name / user.email 확인)"; return 1; }
  # 3) 게임 폴더를 옆으로 옮기고, 그 기록을 04_build/game 아래로 합친다 (subtree merge)
  mv "$G" "$OLD" || return 1
  if git -C "$P" fetch -q "$OLD" "$GBR:refs/astraon/game-import" \
     && git -C "$P" merge -q -s ours --no-commit --allow-unrelated-histories refs/astraon/game-import >/dev/null 2>&1 \
     && git -C "$P" read-tree --prefix=04_build/game/ -u refs/astraon/game-import \
     && git -C "$P" commit -q -m "chore: 게임 저장소($GBR)를 04_build/game으로 합침"; then
    git -C "$P" update-ref -d refs/astraon/game-import
  else
    echo "  ! 합치기 실패. 되돌립니다"
    git -C "$P" merge --abort 2>/dev/null; git -C "$P" reset -q --hard HEAD 2>/dev/null
    rm -rf "$G"; mv "$OLD" "$G"; git -C "$P" update-ref -d refs/astraon/game-import 2>/dev/null
    return 1
  fi
  # 4) 커밋되지 않던 파일(node_modules, qa/builds, .godot …)을 되돌려 놓는다
  # (macOS 15의 rsync는 openrsync라 옵션 호환이 달라 tar로 옮긴다. -k: 있는 파일은 건드리지 않음)
  (cd "$OLD" && tar -cf - --exclude ./.git .) | (cd "$G" && tar -xkf - 2>/dev/null) || true
  local left; left="$(git -C "$P" status --porcelain -- 04_build/game | wc -l | tr -d ' ')"
  [ "$left" -gt 0 ] && echo "  ! 게임 폴더에 커밋 안 된 파일 ${left}개가 보입니다(무시 규칙 차이). git -C \"$P\" status 로 확인하세요"
  # 5) 예전 .git 보관, 옆으로 옮긴 폴더 삭제
  mkdir -p "$(dirname "$BK")" && mv "$OLD/.git" "$BK" && rm -rf "$OLD"
  echo "  ✓ 합침 완료: 브랜치 dev, 예전 게임 .git은 $BK"
  [ -n "$GREMOTE" ] && echo "  · 예전 게임 원격($GREMOTE)은 더 쓰지 않습니다. 프로젝트 원격은 Discord에서 '저장소 연결해줘 <주소>'"
  if [ -f "$G/qa/verify_plan.md" ] && grep -q "worktree: 지원" "$G/qa/verify_plan.md" && ! grep -q "worktree: 지원 (prefix)" "$G/qa/verify_plan.md"; then
    echo "  · 검증 도구를 새 구조에 맞춰야 합니다. 아래 engineer 카드가 필요합니다 (Producer가 실행했다면 직접 만들고, 대표가 실행했다면 Producer에게 그대로 보내세요):"
    echo "    \"$slug에 [빌드:수정] verify worktree 경로 카드 만들어줘: tools/verify --commit이 저장소 루트(git rev-parse --show-toplevel) 기준으로 04_build/qa_worktree/<card id>에 worktree를 만들고, 그 안의 \$(git rev-parse --show-prefix) 폴더에서 suite를 돌리게 고치고, verify_plan.md를 'worktree: 지원 (prefix)'로 바꿔줘\""
    echo "    (그 전까지 tech-qa는 --commit 없이 본 폴더에서 검증합니다)"
  fi
  report "$P"
}

rc=0
for P in "${TARGETS[@]}"; do
  echo "■ $P"
  [ -d "$P" ] || { echo "  ! 폴더 없음"; rc=1; continue; }
  if [ "$CMD" = migrate ]; then migrate_one "$P" || rc=1; else setup_one "$P"; fi
done
[ "$DRY" = 1 ] && echo "(dry-run) 아무것도 바꾸지 않았습니다"
exit $rc
