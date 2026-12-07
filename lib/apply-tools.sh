#!/bin/bash
# Astraon Ai Game Studio: 봇마다 필요 없는 도구를 끈다(config.yaml의 agent.disabled_toolsets).
# --skills를 붙이면 Hermes 기본 스킬도 정리한다(선택. engineer·tech-qa는 codex·claude-code 때문에 남긴다).
# - 바꾸기 전 config.yaml을 ~/.hermes/astraon-backups/<시각>/<프로필>/로 복사한다.
# - 이미 끈 다른 도구는 그대로 두고 정책 목록을 더한다. 켜 둘 도구(kanban, skills, file 등)는 목록에서 뺀다.
# - .env, 메모리, 세션, 다른 설정은 건드리지 않는다. 여러 번 실행해도 안전하다.
#
# 사용법: ./astraon tools               적용
#         ./astraon tools --dry-run     바뀔 내용만 출력
#         ./astraon tools --skills      기본 스킬도 정리 (선택: 스킬 목록 약 3K 토큰 절약)
#         ./astraon tools --producer-no-cron   Producer의 cronjob도 끔 (정기 보고를 안 쓸 때)
set -uo pipefail

DRY=0; SKILLS=0; export PRODUCER_NO_CRON=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --skills) SKILLS=1 ;;
    --no-skills) SKILLS=0 ;;
    --producer-no-cron) PRODUCER_NO_CRON=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "알 수 없는 옵션: $arg (--help 참고)"; exit 2 ;;
  esac
done

LIB="$(cd "$(dirname "$0")" && pwd)"; PKG="$(dirname "$LIB")"
. "$LIB/tool-policy.sh"
HP="$HOME/.hermes/profiles"
TS="$(date +%Y%m%d-%H%M%S)"
BK="$HOME/.hermes/astraon-backups/$TS"
PROFILES="producer researcher game-designer systems-designer art-director engineer sound-director writer tech-qa"
for d in "$HP"/producer-*/; do [ -d "$d" ] && PROFILES="$PROFILES $(basename "$d")"; done

command -v python3 >/dev/null 2>&1 || { echo "python3가 필요합니다 (xcode-select --install)"; exit 1; }
[ "$DRY" = 1 ] && echo "== dry-run: 실제로 바꾸는 것은 없습니다 =="

changed=0
for p in $PROFILES; do
  dir="$HP/$p"
  if [ ! -d "$dir" ]; then echo "- $p: 프로필 없음, 건너뜀"; continue; fi
  off="$(disabled_for "$p")"
  cfg="$dir/config.yaml"
  if [ "$DRY" = 0 ]; then
    mkdir -p "$BK/$p"
    if [ -f "$cfg" ]; then cp -p "$cfg" "$BK/$p/config.yaml"; else touch "$cfg"; fi
  fi
  result="$(DRY="$DRY" OFF="$off" NEVER="$NEVER_OFF $(keep_for "$p")" python3 - "$cfg" <<'PY'
import os, re, sys
path = sys.argv[1]
off = os.environ["OFF"].split()
never = set(os.environ["NEVER"].split())
dry = os.environ["DRY"] == "1"
try:
    lines = open(path, encoding="utf-8").read().split("\n")
except FileNotFoundError:
    lines = []
# agent: 블록 찾기
a = next((i for i, l in enumerate(lines) if re.match(r"^agent:\s*(#.*)?$", l)), None)
if a is None and any(re.match(r"^agent:\s*\S", l) for l in lines):
    print("SKIP agent: 값이 한 줄로 되어 있어 자동으로 고치지 않음 (config.yaml을 직접 고치세요)"); sys.exit(0)
existing, indent = [], "  "
if a is not None:
    end = len(lines)
    for j in range(a + 1, len(lines)):
        if lines[j].strip() and not lines[j].startswith((" ", "\t")) and not lines[j].lstrip().startswith("#"):
            end = j; break
    kids = [l for l in lines[a + 1:end] if l.strip() and not l.lstrip().startswith("#")]
    if kids: indent = re.match(r"^(\s*)", kids[0]).group(1) or "  "
    # 기존 disabled_toolsets 읽고 지우기
    k = a + 1
    while k < end:
        m = re.match(r"^(\s*)disabled_toolsets:\s*(.*)$", lines[k])
        if m:
            val = m.group(2).split("#")[0].strip()
            rm = [k]
            if val.startswith("["):
                existing += [x.strip().strip("'\"") for x in val.strip("[]").split(",") if x.strip()]
            else:
                q = k + 1
                while q < end and re.match(r"^\s+-\s*", lines[q]):
                    existing.append(lines[q].split("-", 1)[1].split("#")[0].strip().strip("'\"")); rm.append(q); q += 1
            for r in reversed(rm): del lines[r]
            end -= len(rm)
            continue
        k += 1
merged = [t for t in off]
for t in existing:
    if t and t not in merged and t not in never: merged.append(t)
newline = f"{indent}disabled_toolsets: [{', '.join(merged)}]"
before = sorted(set(existing)); after = sorted(set(merged))
if a is None:
    if lines and lines[-1] == "": lines.insert(len(lines) - 1, "agent:"); lines.insert(len(lines) - 1, newline)
    else: lines += ["agent:", newline, ""]
else:
    lines.insert(a + 1, newline)
if before == after:
    print("SAME " + ", ".join(after)); sys.exit(0)
if not dry:
    open(path, "w", encoding="utf-8").write("\n".join(lines))
print("CHANGED " + ", ".join(after))
PY
)"
  case "$result" in
    SAME*) echo "- $p: 그대로 (끈 도구: ${result#SAME })"; [ "$DRY" = 0 ] && rm -rf "${BK:?}/$p" ;;
    SKIP*) echo "- $p: ${result#SKIP }"; [ "$DRY" = 0 ] && rm -rf "${BK:?}/$p" ;;
    CHANGED*) echo "- $p: 끈 도구 → ${result#CHANGED }"; changed=1 ;;
    *) echo "- $p: 처리 실패: $result" ;;
  esac
done
[ "$DRY" = 0 ] && rmdir "$BK" 2>/dev/null
[ "$changed" = 1 ] && [ "$DRY" = 0 ] && echo "  (바꾸기 전 config.yaml: ${BK#$HOME/}/)"

# ---------------------------------------------------------------- Hermes 기본 스킬
if [ "$SKILLS" = 1 ]; then
  echo
  echo "Hermes 기본 스킬 정리 (손대지 않은 기본 스킬만 지움, 패키지 스킬은 그대로)"
  for p in $PROFILES; do
    [ -d "$HP/$p" ] || continue
    if keeps_bundled_skills "$p"; then echo "- $p: 남김 (codex·claude-code 필요)"; continue; fi
    if [ -f "$HP/$p/.no-bundled-skills" ]; then echo "- $p: 이미 정리됨"; continue; fi
    if [ "$DRY" = 1 ]; then echo "- $p: (dry-run) hermes -p $p skills opt-out --remove"; continue; fi
    echo "- $p: hermes -p $p skills opt-out --remove (확인을 물으면 y)"
    if hermes -p "$p" skills opt-out --remove; then touch "$HP/$p/.no-bundled-skills"; else echo "  실패: 위 메시지 확인 후 직접 실행"; fi
  done
fi

echo
if [ "$DRY" = 1 ]; then echo "dry-run 끝. 적용하려면 ./astraon tools"; elif [ "${ASTRAON_QUIET:-0}" != 1 ]; then
cat <<'TXT'
남은 일:
  - hermes gateway restart --all   (새 대화부터 적용)
  - 확인: hermes -p writer chat -q "쓸 수 있는 도구 이름만 나열해줘"
  - ./astraon check 의 '도구' 칸이 모두 ✓인지 확인
TXT
fi
