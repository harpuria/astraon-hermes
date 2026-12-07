#!/bin/bash
# Astraon Ai Game Studio: 프로젝트의 다시 만들 수 있는 파일을 지워 디스크를 확보한다.
# 지우는 것은 모두 커밋에서 다시 만들 수 있는 것뿐이다. 기획서·에셋·코드·검증 보고서(qa/verify_<ID>.md)는 건드리지 않는다.
#
# 기본 정리:
#   04_build/game/qa/builds/     latest/와 최근 카드 N개(기본 3)만 남김
#   04_build/game/qa/verify/     최근 카드 N개(기본 5)의 실행 기록만 남김
#   04_build/qa_worktree/        검증용 코드 사본 전체 (검증이 돌고 있으면 건너뜀)
#   04_build/game/test-results/, playwright-report/
# --deep 추가: node_modules/, .godot/, dist/, build/ (다음 빌드 때 다시 설치·import 하므로 시간이 걸림.
#              이 프로젝트 카드가 running이면 건너뜀)
#
# 사용법:
#   ./astraon clean <project> | --all [--deep] [--keep-builds N] [--keep-verify N] [--dry-run] [-y]
set -uo pipefail

WS="$HOME/Workspace"
DEEP=0; DRY=0; YES=0; KB=3; KV=5; TARGETS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --deep) DEEP=1; shift ;;
    --dry-run) DRY=1; shift ;;
    -y|--yes) YES=1; shift ;;
    --keep-builds) KB="${2:-3}"; shift 2 ;;
    --keep-verify) KV="${2:-5}"; shift 2 ;;
    --all) for d in "$WS"/*/; do d="${d%/}"; [ "$(basename "$d")" = "_studio" ] && continue; [ -f "$d/00_project.md" ] && TARGETS+=("$d"); done; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    -*) echo "알 수 없는 옵션: $1" >&2; exit 1 ;;
    /*) TARGETS+=("${1%/}"); shift ;;
    *) TARGETS+=("$WS/${1%/}"); shift ;;
  esac
done
[ ${#TARGETS[@]} -eq 0 ] && { sed -n '2,15p' "$0"; exit 1; }
case "$KB$KV" in *[!0-9]*) echo "--keep-builds / --keep-verify는 숫자" >&2; exit 1;; esac

# 실행 중인 검증·카드 확인
PS="$(ps -axo command 2>/dev/null || true)"
RUNNING_CARDS=""
# 돌고 있는 카드의 프로젝트(tenant) 목록. JSON을 못 읽으면 표 출력 전체를 쓴다
if command -v hermes >/dev/null 2>&1; then
  RUNNING_CARDS="$(hermes kanban list --status running --json 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
d = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
for t in d:
    if t.get("status", "running") == "running":
        print(t.get("tenant") or "", t.get("title") or "")' 2>/dev/null)" || RUNNING_CARDS="$(hermes kanban list --status running 2>/dev/null || true)"
fi

CAND=()   # 지울 경로
add() { [ -e "$1" ] && CAND+=("$1"); }
older_than_newest() { # $1 폴더, $2 남길 개수, $3 제외할 이름 — 오래된 하위 항목 출력
  [ -d "$1" ] || return 0
  ls -1t "$1" 2>/dev/null | grep -vx -- "${3:-}" | grep -v '^\.' | tail -n +"$(( $2 + 1 ))" | while IFS= read -r n; do echo "$1/$n"; done
}

for P in "${TARGETS[@]}"; do
  G="$P/04_build/game"; slug="$(basename "$P")"
  [ -d "$P/04_build" ] || continue
  while IFS= read -r x; do [ -n "$x" ] && add "$x"; done < <(older_than_newest "$G/qa/builds" "$KB" latest)
  while IFS= read -r x; do [ -n "$x" ] && add "$x"; done < <(older_than_newest "$G/qa/verify" "$KV" "")
  add "$G/test-results"; add "$G/playwright-report"
  if [ -d "$P/04_build/qa_worktree" ]; then
    if printf '%s\n' "$PS" | grep -F -- "$P/04_build" | grep -q -E 'tools/verify|qa_worktree'; then
      echo "· $slug: 검증이 돌고 있어 qa_worktree는 건너뜁니다"
    else
      for w in "$P/04_build/qa_worktree"/*; do add "$w"; done
    fi
  fi
  if [ "$DEEP" = 1 ]; then
    if printf '%s\n' "$RUNNING_CARDS" | grep -qE -- "(^|[[:space:]])${slug}([[:space:]]|$)"; then
      echo "· $slug: 진행 중인 카드가 있어 --deep 대상은 건너뜁니다"
    else
      add "$G/node_modules"; add "$G/.godot"; add "$G/dist"; add "$G/build"
    fi
  fi
done

[ ${#CAND[@]} -eq 0 ] && { echo "정리할 것이 없습니다"; exit 0; }

total=0
echo "지울 대상:"
for c in "${CAND[@]}"; do
  k="$(du -sk "$c" 2>/dev/null | cut -f1)"; k="${k:-0}"; total=$((total + k))
  printf '  %8s  %s\n' "$(awk -v k="$k" 'BEGIN{ if (k>=1048576) printf "%.1fG", k/1048576; else if (k>=1024) printf "%.0fM", k/1024; else printf "%dK", k }')" "${c#$WS/}"
done
echo "합계: $(awk -v k="$total" 'BEGIN{ if (k>=1048576) printf "%.1fGB", k/1048576; else printf "%.0fMB", k/1024 }') (${#CAND[@]}개)"
[ "$DRY" = 1 ] && { echo "(dry-run) 아무것도 지우지 않았습니다"; exit 0; }
if [ "$YES" = 0 ]; then read -r -p "지울까요? [y/N] " a; case "$a" in y|Y|yes) ;; *) echo "취소"; exit 0;; esac; fi

for c in "${CAND[@]}"; do
  case "$c" in
    */04_build/qa_worktree/*)
      g="${c%/04_build/qa_worktree/*}/04_build/game"
      git -C "$g" worktree remove --force "$c" >/dev/null 2>&1 || rm -rf "$c" ;;
    *) rm -rf "$c" ;;
  esac
done
for P in "${TARGETS[@]}"; do [ -d "$P/04_build/game/.git" ] && git -C "$P/04_build/game" worktree prune 2>/dev/null; done
echo "정리 완료"
