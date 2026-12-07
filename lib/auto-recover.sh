#!/bin/bash
# Astraon Ai Game Studio: 멈춘 작업 자동 재개 (Hermes cron 두 개, 게이트웨이 안에서 돈다).
#   astraon-recover (producer만, 15분마다, 토큰 0): 사용량 한도·네트워크·시간 초과로 막힌 카드를 원인이 풀리면 다시 시작
#   astraon-idle    (Producer마다, 30분마다): 보드가 멈췄는데 새로 끝난 카드가 있을 때만 Producer를 깨워
#                   밀린 결재·보고를 처리하게 한다 (아니면 토큰 0)
#
# 사용법: ./astraon recover            켜기 (update·setup이 자동으로 실행, 여러 번 실행해도 안전)
#         ./astraon recover status     예약 상태와 최근 기록
#         ./astraon recover run [--dry-run]   막힌 카드 복구를 지금 한 번 실행 (--dry-run: 대상만 보기)
#         ./astraon recover off        끄기
set -uo pipefail
LIB="$(cd "$(dirname "$0")" && pwd)"
HP="$HOME/.hermes/profiles"
LOG="$HOME/Workspace/_studio/logs/kanban-recover.log"
ACTION="${1:-on}"; [ $# -gt 0 ] && shift
QUIET="${ASTRAON_QUIET:-0}"

IDLE_PROMPT='스크립트 출력에 보드가 멈춘 프로젝트가 있다. 그 프로젝트만 본다. SOUL의 "Owed work is done, not reported"와 kanban-notices 스킬의 밀린 결재 확인대로, 카드가 모두 끝났는데 보내지 않은 결재 요청이나 보고(환경 점검 결과 포함)가 있으면 지금 처리하고 CEO에게 보낸다. 막힌 카드는 kanban-notices 스킬대로 처리한다(일시 오류는 자동 재시도에 맡긴다). 할 일이 없으면 [SILENT]만 답한다. 상태 보고나 제안은 보내지 않는다.'

die() { echo "오류: $*" >&2; exit 1; }
producers() { local d; for d in "$HP"/producer "$HP"/producer-*; do [ -d "$d" ] && basename "$d"; done; }
has_job() { local l; l="$(hermes -p "$1" cron list 2>/dev/null || true)"; case "$l" in *"$2"*) return 0;; *) return 1;; esac; }

case "$ACTION" in
  -h|--help|help) sed -n '2,10p' "$0"; exit 0 ;;
  run) exec bash "$LIB/cron/astraon-recover.sh" -v "$@" ;;
  status)
    command -v hermes >/dev/null 2>&1 || die "hermes 명령이 없습니다"
    for p in $(producers); do
      echo "== $p"; hermes -p "$p" cron list 2>/dev/null | grep -E "astraon-(recover|idle)" || echo "  예약 없음 (./astraon recover 로 켜기)"
    done
    echo; echo "== 최근 복구 기록 ($LOG)"; [ -f "$LOG" ] && tail -n 15 "$LOG" || echo "  아직 없음"
    exit 0 ;;
  off)
    command -v hermes >/dev/null 2>&1 || die "hermes 명령이 없습니다"
    for p in $(producers); do
      for j in astraon-recover astraon-idle; do
        has_job "$p" "$j" || continue
        if hermes -p "$p" cron remove "$j" >/dev/null 2>&1 || hermes -p "$p" cron delete "$j" >/dev/null 2>&1; then echo "끔: $p $j"
        else echo "자동으로 못 지움: $p $j → hermes -p $p cron list 에서 ID를 확인해 지워 주세요"; fi
      done
    done
    exit 0 ;;
  on) ;;
  *) die "알 수 없는 명령: $ACTION (--help 참고)" ;;
esac

# ---- 켜기 ----
command -v hermes >/dev/null 2>&1 || { echo "자동 재개: hermes 명령이 없어 건너뜀"; exit 0; }
fail=0
for p in $(producers); do
  sd="$HP/$p/scripts"; mkdir -p "$sd"
  sed "s/__PROFILE__/$p/" "$LIB/cron/astraon-idle.sh" > "$sd/astraon-idle.sh" && chmod +x "$sd/astraon-idle.sh"
  [ "$p" = producer ] && cp "$LIB/cron/astraon-recover.sh" "$sd/astraon-recover.sh" && chmod +x "$sd/astraon-recover.sh"
  # cron으로 깨어난 Producer도 칸반 도구를 쓰게 한다 (Discord와 같은 방식)
  hermes -p "$p" tools enable kanban --platform cron >/dev/null 2>&1 || true

  if [ "$p" = producer ]; then
    if has_job "$p" astraon-recover; then [ "$QUIET" = 1 ] || echo "자동 재개: $p astraon-recover 이미 있음"
    elif hermes -p "$p" cron create "every 15m" --no-agent --script astraon-recover.sh --deliver discord --name astraon-recover >/dev/null 2>&1; then
      echo "자동 재개: $p 막힌 카드 복구 예약 (15분마다)"
    else fail=1; echo "자동 재개: $p 막힌 카드 복구 예약 실패"; fi
  fi
  if has_job "$p" astraon-idle; then [ "$QUIET" = 1 ] || echo "자동 재개: $p astraon-idle 이미 있음"
  elif hermes -p "$p" cron create "every 30m" "$IDLE_PROMPT" --script astraon-idle.sh --deliver discord --name astraon-idle >/dev/null 2>&1; then
    echo "자동 재개: $p 밀린 일 확인 예약 (30분마다, 보드가 멈췄을 때만 깨움)"
  else fail=1; echo "자동 재개: $p 밀린 일 확인 예약 실패"; fi
done
if [ "$fail" = 1 ]; then
  echo "  → Discord에서 Producer에게 \"자동 재개 켜줘\"라고 보내면 Producer가 직접 예약합니다 (스크립트는 이미 복사됨)."
fi
exit 0
