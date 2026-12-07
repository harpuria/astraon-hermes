#!/bin/bash
# Astraon Ai Game Studio: Hermes 환경(프로필·설정·키·예약 작업)을 백업한다.
#   게이트웨이를 잠시 멈추고 hermes backup을 만든 뒤 다시 켠다. 결과는 ~/Workspace/_studio/backup/ 에 모은다.
#   zip에는 키가 들어 있으므로 본인만 읽을 수 있게(600) 둔다. Git·클라우드 동기화 폴더에 올리지 않는다.
#   프로젝트 파일(기획서·코드)은 Discord에서 "푸시해줘"로 원격 저장소에 올린다(이 백업에는 없음).
#
# 사용법: ./astraon backup [--keep N] [-y]
#   --keep N   최근 N개만 남김 (기본 5)
#   -y         돌고 있는 카드가 있어도 묻지 않음 (그 카드는 멈췄다가 다시 시작된다)
set -uo pipefail

DEST="$HOME/Workspace/_studio/backup"
KEEP=5; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --keep) KEEP="${2:-5}"; shift 2 ;;
    -y|--yes) YES=1; shift ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "알 수 없는 옵션: $1" >&2; exit 1 ;;
  esac
done
case "$KEEP" in ''|*[!0-9]*) echo "--keep은 숫자" >&2; exit 1;; esac
command -v hermes >/dev/null 2>&1 || { echo "hermes 명령이 없습니다"; exit 1; }
mkdir -p "$DEST" && chmod 700 "$DEST"

# 돌고 있는 카드 확인
running="$(hermes kanban list --status running --json 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
d = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
print(sum(1 for t in d if t.get("status", "running") == "running"))' 2>/dev/null || echo 0)"
if [ "$YES" = 0 ] && [ "${running:-0}" -gt 0 ]; then
  read -r -p "돌고 있는 카드가 ${running}개 있습니다. 게이트웨이를 멈추면 그 카드는 멈췄다가 다시 시작됩니다. 계속할까요? [y/N] " a
  case "$a" in y|Y|yes) ;; *) echo "취소. 카드가 끝난 뒤 다시 실행하세요"; exit 0 ;; esac
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
TARGET="$DEST/hermes-$STAMP.zip"
MARK="$(mktemp)"   # 이 시각 이후에 생긴 zip을 찾기 위한 기준

restart() { echo "게이트웨이 다시 시작"; hermes gateway start >/dev/null 2>&1 || hermes gateway restart --all >/dev/null 2>&1 || echo "  ! 게이트웨이를 켜지 못했습니다: hermes gateway start"; }
echo "게이트웨이 멈춤"
hermes gateway stop >/dev/null 2>&1 || echo "  (게이트웨이가 이미 멈춰 있거나 멈추지 못함, 계속)"
trap restart EXIT

# 출력 위치 옵션이 있으면 쓰고, 없으면 새로 생긴 zip을 찾아 옮긴다
HELP="$(hermes backup --help 2>&1 || true)"
ok=1
re_o='(^|[^[:alnum:]-])-o([^[:alnum:]-]|$)'
if [[ "$HELP" == *--output* ]]; then hermes backup --output "$TARGET" || ok=0
elif [[ $HELP =~ $re_o ]]; then hermes backup -o "$TARGET" || ok=0
else (cd "$DEST" && hermes backup) || ok=0
fi
if [ ! -f "$TARGET" ]; then
  # 출력 위치를 지정하지 못한 경우: 방금 생긴 zip을 찾아 옮긴다
  found=""
  for d in "$DEST" "$HOME/.hermes" "$HOME" "$HOME/Downloads" "$HOME/Desktop"; do
    [ -d "$d" ] || continue
    found="$(find "$d" -maxdepth 2 -name '*.zip' -newer "$MARK" -type f 2>/dev/null | head -n 1)"
    [ -n "$found" ] && break
  done
  [ -n "$found" ] && mv "$found" "$TARGET"
fi
rm -f "$MARK"
if [ "$ok" = 0 ] || [ ! -f "$TARGET" ]; then
  echo "! 백업 파일을 찾지 못했습니다. 위 메시지를 확인하고, 필요하면 hermes backup --help 로 출력 위치를 확인하세요"
  exit 1
fi
chmod 600 "$TARGET"
trap - EXIT; restart
echo "백업: $TARGET ($(du -h "$TARGET" | cut -f1))"

# 오래된 백업 정리
n=0
ls -1t "$DEST" 2>/dev/null | grep -E '^hermes-[0-9-]+\.zip$' | while IFS= read -r f; do
  n=$((n+1)); [ "$n" -gt "$KEEP" ] && rm -f "$DEST/$f" && echo "정리: $f"
done
echo "보관: 최근 ${KEEP}개 (~/Workspace/_studio/backup/). 키가 들어 있으니 다른 곳에 올리지 마세요."
