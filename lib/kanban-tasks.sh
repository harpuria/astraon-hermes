#!/bin/bash
# Astraon Ai Game Studio: Kanban 카드를 직접 보관(archive)한다.
# 봇에게는 카드 정리 도구가 없으므로 대표가 이 스크립트나 Discord의 /kanban archive 로 정리한다.
# 보관하면 보드에서 숨겨지고, 돌던 카드는 멈추고, 다시 시작되지 않는다(사실상 삭제).
#
# 사용법:
#   ./astraon cards archive                                         보드의 카드 전체 보관 (기본값)
#   ./astraon cards archive <카드ID> [<카드ID> ...]                 지정한 카드만
#   ./astraon cards archive --project <slug> [--status <상태>]      조건에 맞는 카드만
#   ./astraon cards list [--project <slug>] [--status <상태>]       카드 목록 보기
#   공통 옵션: -y (확인 묻지 않음), --dry-run (대상만 보여 주고 아무것도 안 함)
#   상태: triage todo ready running blocked review done
#
# 실행 전 항상 대상 카드(상태별 개수)를 보여 주고 확인을 한 번 받는다.
set -uo pipefail

die() { echo "오류: $*" >&2; exit 1; }
table() { if command -v column >/dev/null 2>&1; then column -t -s $'\t'; else cat; fi; }
command -v hermes >/dev/null 2>&1 || die "hermes 명령이 없습니다"

ACTION="${1:-}"; [ -n "$ACTION" ] && shift
case "$ACTION" in list|archive) ;; -h|--help|"") sed -n '2,14p' "$0"; exit 0 ;; *) die "알 수 없는 명령: $ACTION (--help 참고)";; esac

PROJECT=""; STATUS=""; YES=0; DRY=0; IDS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --project) PROJECT="${2:-}"; shift 2 ;;
    --status) STATUS="${2:-}"; shift 2 ;;
    -y|--yes) YES=1; shift ;;
    --dry-run) DRY=1; shift ;;
    -*) die "알 수 없는 옵션: $1" ;;
    *) IDS+=("$1"); shift ;;
  esac
done

# 이 Hermes 버전의 list가 무엇을 지원하는지 도움말에서 확인한다 (출력을 먼저 받아 pipefail 문제를 피한다)
LHELP="$(hermes kanban list --help 2>&1 || true)"
has_flag() { case "$LHELP" in *"$1"*) return 0;; *) return 1;; esac; }

list_json() {
  local args=(kanban list)
  [ -n "$PROJECT" ] && has_flag "--tenant" && args+=(--tenant "$PROJECT")
  [ -n "$STATUS" ] && has_flag "--status" && args+=(--status "$STATUS")
  args+=(--json)
  hermes "${args[@]}" 2>/dev/null
}
parse_json() { # stdin: JSON, 출력: id<TAB>상태<TAB>프로젝트<TAB>담당<TAB>제목 (이미 보관된 카드는 뺀다)
  PROJECT="$PROJECT" STATUS="$STATUS" python3 -c '
import json, os, sys
try: d = json.load(sys.stdin)
except Exception: sys.exit(3)
items = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
pj, st = os.environ["PROJECT"], os.environ["STATUS"]
for t in items:
    g = lambda *k: next((str(t[x]) for x in k if t.get(x) not in (None, "")), "")
    tid, status, tenant = g("id", "task_id"), g("status"), g("tenant")
    if status == "archived": continue
    if pj and tenant != pj: continue
    if st and status != st: continue
    print("\t".join([tid, status, tenant or "-", g("assignee", "profile") or "-", g("title", "name")[:70]]))
'
}

if [ "$ACTION" = "list" ]; then
  if has_flag "--json" && command -v python3 >/dev/null 2>&1; then
    rows="$(list_json | parse_json)"; rc=$?
    if [ $rc -eq 0 ]; then
      [ -z "$rows" ] && { echo "해당 카드 없음"; exit 0; }
      printf 'ID\t상태\t프로젝트\t담당\t제목\n%s\n' "$rows" | table; exit 0
    fi
  fi
  args=(kanban list); [ -n "$PROJECT" ] && has_flag "--tenant" && args+=(--tenant "$PROJECT"); [ -n "$STATUS" ] && has_flag "--status" && args+=(--status "$STATUS")
  hermes "${args[@]}"; exit $?
fi

# 대상 정하기: ID를 줬으면 그 ID, 조건을 줬으면 조건, 아무것도 없으면 보드 전체(기본값)
ALL=0; RUNNING=0
if [ ${#IDS[@]} -eq 0 ]; then
  [ -z "$PROJECT" ] && [ -z "$STATUS" ] && ALL=1
  has_flag "--json" || die "이 Hermes 버전의 'kanban list'가 --json을 지원하지 않아 전체·조건 보관을 못 합니다. 카드 ID를 직접 주세요 (./astraon cards list 로 확인)"
  command -v python3 >/dev/null 2>&1 || die "python3가 필요합니다 (xcode-select --install)"
  rows="$(list_json | parse_json)" || die "카드 목록을 읽지 못했습니다. 카드 ID를 직접 주세요"
  [ -z "$rows" ] && { echo "보관할 카드 없음"; exit 0; }
  while IFS=$'\t' read -r id st _; do IDS+=("$id"); [ "$st" = "running" ] && RUNNING=$((RUNNING+1)); done <<< "$rows"
  if [ "$ALL" = 1 ]; then echo "대상: 보드의 카드 전체 ${#IDS[@]}개"; else echo "대상 카드 ${#IDS[@]}개:"; fi
  echo "상태별: $(cut -f2 <<< "$rows" | sort | uniq -c | awk '{printf "%s %s개  ", $2, $1}')"
  n="$(wc -l <<< "$rows" | tr -d ' ')"
  printf 'ID\t상태\t프로젝트\t담당\t제목\n%s\n' "$(head -n 30 <<< "$rows")" | table
  [ "$n" -gt 30 ] && echo "... 외 $((n-30))개 (전체 목록: ./astraon cards list)"
else
  for id in "${IDS[@]}"; do case "$id" in *[!A-Za-z0-9_.:-]*) die "카드 ID 모양이 이상합니다: $id";; esac; done
  echo "대상 카드 ${#IDS[@]}개:"
  for id in "${IDS[@]}"; do
    info="$(hermes kanban show "$id" 2>&1 | head -n 4)" || true
    echo "- $id"; printf '%s\n' "$info" | sed 's/^/    /'
  done
fi
for id in "${IDS[@]}"; do case "$id" in *[!A-Za-z0-9_.:-]*) die "카드 ID 모양이 이상합니다: $id";; esac; done

if [ "$DRY" = 1 ]; then echo; echo "(dry-run) hermes kanban archive ${IDS[*]}"; exit 0; fi

echo
if [ "$YES" = 0 ]; then
  msg="위 카드 ${#IDS[@]}개를 보관할까요?"; [ "$ALL" = 1 ] && msg="보드의 카드 전체 ${#IDS[@]}개를 보관할까요?"
  [ "$RUNNING" -gt 0 ] && msg="$msg 돌고 있는 카드 ${RUNNING}개는 멈춥니다."
  read -r -p "$msg [y/N] " a; case "$a" in y|Y|yes) ;; *) echo "취소"; exit 0;; esac
fi
hermes kanban archive "${IDS[@]}"; rc=$?
[ $rc -eq 0 ] && echo "보관 완료 (${#IDS[@]}개)" || echo "보관 실패 (위 메시지 확인)"
exit $rc
