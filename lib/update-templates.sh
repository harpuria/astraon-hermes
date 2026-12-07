#!/bin/bash
# Astraon Ai Game Studio: 게임 템플릿 3개를 최신으로 맞춘다.
#   없으면 복제하고, 있으면 기본 브랜치를 fast-forward로만 갱신한다.
#   로컬 수정이 있거나 다른 브랜치에 있으면 건드리지 않고 건너뛴다(덮어쓰기·강제 갱신 없음).
#   바뀐 커밋 목록을 보여 주고 _studio/game-templates/UPDATE_LOG.md에 한 줄씩 남긴다.
#   이미 만든 게임 프로젝트(04_build/game)는 바뀌지 않는다. 게임에 반영하려면 템플릿의 APPLYING 절차를 따른다.
#
# 사용법: ./astraon templates            갱신
#         ./astraon templates --dry-run  무엇을 할지만 출력 (원격 확인만, 바꾸지 않음)
# 위치 바꾸기: TEMPLATES_DIR=~/Projects/templates ./astraon templates
set -uo pipefail

DRY=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    *) echo "알 수 없는 옵션: $arg (--help 참고)"; exit 2 ;;
  esac
done

BASE_DIR="${TEMPLATES_DIR:-$HOME/Workspace/_studio/game-templates}"
GITHUB_OWNER="harpuria"
REPOS="phaser-web-template godot-mobile-template godot-pc-template"
LOG="$BASE_DIR/UPDATE_LOG.md"
NOW="$(date '+%Y-%m-%d %H:%M')"

have() { command -v "$1" >/dev/null 2>&1; }

# 비공개 저장소: gh 로그인이 있으면 gh를 자격 증명으로 쓰고, 비밀번호 입력 창은 띄우지 않는다
export GIT_TERMINAL_PROMPT=0
GH_OK=0
if have gh && gh auth status >/dev/null 2>&1; then GH_OK=1; fi
g() {
  if [ "$GH_OK" = 1 ]; then git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"
  else GIT_SSH_COMMAND="ssh -o BatchMode=yes" git "$@"; fi
}

if [ "$DRY" = 1 ]; then echo "== dry-run: 실제로 바꾸는 것은 없습니다 =="; else mkdir -p "$BASE_DIR" || exit 1; fi
[ "$DRY" = 1 ] || [ -f "$LOG" ] || printf '# 템플릿 갱신 기록\n\n| 시각 | 템플릿 | 결과 | 이전 → 지금 |\n|---|---|---|---|\n' > "$LOG"
log() { [ "$DRY" = 1 ] || printf '| %s | %s | %s | %s |\n' "$NOW" "$1" "$2" "$3" >> "$LOG"; }

FAILED=0; SUMMARY=""
note() { SUMMARY="${SUMMARY}  $1"$'\n'; }

for REPO in $REPOS; do
  DIR="$BASE_DIR/$REPO"
  echo "========================================"
  echo "$REPO"
  echo "========================================"

  # 1) 없으면 복제
  if [ ! -e "$DIR" ]; then
    if [ "$DRY" = 1 ]; then echo "  (dry-run) 복제 예정"; note "$REPO: 복제 예정"; continue; fi
    ok=0
    if [ "$GH_OK" = 1 ]; then
      gh repo clone "$GITHUB_OWNER/$REPO" "$DIR" -- --quiet && ok=1
    else
      git clone --quiet "https://github.com/$GITHUB_OWNER/$REPO.git" "$DIR" 2>/dev/null && ok=1 \
        || { rm -rf "$DIR" 2>/dev/null; GIT_SSH_COMMAND="ssh -o BatchMode=yes" git clone --quiet "git@github.com:$GITHUB_OWNER/$REPO.git" "$DIR" && ok=1; }
    fi
    if [ "$ok" = 1 ]; then
      new="$(git -C "$DIR" rev-parse --short HEAD)"
      echo "  [복제] $new"; log "$REPO" "복제" "- → $new"; note "$REPO: 복제 ($new)"
    else
      [ -d "$DIR" ] && [ ! -d "$DIR/.git" ] && rmdir "$DIR" 2>/dev/null
      echo "  [실패] 복제하지 못함 (비공개 저장소: gh auth login 확인)"; log "$REPO" "복제 실패" "-"; note "$REPO: 복제 실패"; FAILED=1
    fi
    echo; continue
  fi

  # 2) 있으면 상태 확인
  if [ ! -d "$DIR/.git" ]; then
    echo "  [건너뜀] 폴더는 있지만 Git 저장소가 아님. 건드리지 않습니다."; note "$REPO: Git 저장소 아님 (직접 확인)"; FAILED=1; echo; continue
  fi
  old="$(git -C "$DIR" rev-parse --short HEAD 2>/dev/null)"
  if [ -n "$(git -C "$DIR" status --porcelain 2>/dev/null)" ]; then
    echo "  [건너뜀] 로컬 수정이 있습니다. 직접 커밋하거나 되돌린 뒤 다시 실행하세요."
    git -C "$DIR" status --short | head -n 10 | sed 's/^/    /'
    log "$REPO" "건너뜀(로컬 수정)" "$old"; note "$REPO: 로컬 수정 있음, 건너뜀"; FAILED=1; echo; continue
  fi
  if ! g -C "$DIR" fetch --quiet --prune origin; then
    echo "  [실패] 원격을 가져오지 못함 (네트워크·로그인 확인)"; log "$REPO" "가져오기 실패" "$old"; note "$REPO: 가져오기 실패"; FAILED=1; echo; continue
  fi
  def="$(git -C "$DIR" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"
  [ -n "$def" ] || { g -C "$DIR" remote set-head origin --auto >/dev/null 2>&1; def="$(git -C "$DIR" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"; }
  def="${def:-origin/main}"; defb="${def#origin/}"
  cur="$(git -C "$DIR" symbolic-ref --quiet --short HEAD 2>/dev/null || echo '(분리된 HEAD)')"
  if [ "$cur" != "$defb" ]; then
    echo "  [건너뜀] 지금 브랜치가 $cur 입니다 (기본: $defb). 직접 확인하세요."; log "$REPO" "건너뜀(브랜치 $cur)" "$old"; note "$REPO: 기본 브랜치 아님, 건너뜀"; FAILED=1; echo; continue
  fi
  if [ "$(git -C "$DIR" rev-parse HEAD)" = "$(git -C "$DIR" rev-parse "$def")" ]; then
    echo "  [최신] $old"; note "$REPO: 이미 최신 ($old)"; echo; continue
  fi
  if ! git -C "$DIR" merge-base --is-ancestor HEAD "$def"; then
    echo "  [건너뜀] 원격과 갈라졌습니다(로컬에만 있는 커밋). fast-forward가 안 되니 직접 확인하세요."; log "$REPO" "건너뜀(갈라짐)" "$old"; note "$REPO: 원격과 갈라짐, 건너뜀"; FAILED=1; echo; continue
  fi
  echo "  바뀔 커밋:"
  git -C "$DIR" log --oneline --no-decorate HEAD.."$def" | head -n 15 | sed 's/^/    /'
  if [ "$DRY" = 1 ]; then echo "  (dry-run) 갱신 예정"; note "$REPO: 갱신 예정 ($old → $(git -C "$DIR" rev-parse --short "$def"))"; echo; continue; fi
  if git -C "$DIR" merge --ff-only --quiet "$def"; then
    new="$(git -C "$DIR" rev-parse --short HEAD)"
    echo "  [갱신] $old → $new"; log "$REPO" "갱신" "$old → $new"; note "$REPO: 갱신 ($old → $new)"
  else
    echo "  [실패] 갱신하지 못함"; log "$REPO" "갱신 실패" "$old"; note "$REPO: 갱신 실패"; FAILED=1
  fi
  echo
done

[ "$DRY" = 1 ] || bash "$(dirname "$0")/playwright-browsers.sh"
echo
echo "== 요약 =="
printf "%s" "$SUMMARY"
[ "$DRY" = 1 ] || echo "  기록: $LOG"
if [ "$DRY" = 1 ]; then
  echo "dry-run 끝. 적용하려면 ./astraon templates"
elif [ "$FAILED" -eq 0 ]; then
  echo "모든 템플릿이 최신입니다."
  echo "이미 만든 게임에는 자동으로 반영되지 않습니다. 반영하려면 Producer 채널에 \"<프로젝트> 템플릿 업데이트 반영해줘\"."
else
  echo "일부 템플릿은 처리하지 못했습니다. 위 메시지를 확인하세요."
fi
exit "$FAILED"
