#!/bin/bash
# Astraon Ai Game Studio: Producer를 깨울지 정하는 검사 (Hermes cron의 script, 토큰을 쓰지 않음).
# 이 Producer의 프로젝트 중 보드가 멈춘 곳(대기·진행 카드 0개)에 새로 끝난 카드가 생겼으면 깨운다.
# 그때만 Producer가 밀린 결재·보고가 있는지 보고 처리한다. 아니면 {"wakeAgent": false}로 조용히 끝난다.
# - 처음 실행할 때는 지금 상태를 기준으로만 기록하고 깨우지 않는다(예전 프로젝트에 결재를 다시 보내지 않게).
# - 같은 상태로는 한 번만 깨운다.
# install 때 __PROFILE__ 자리에 프로필 이름이 들어간다.
set -uo pipefail
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
SKIP='{"wakeAgent": false}'
command -v hermes >/dev/null 2>&1 || { echo "$SKIP"; exit 0; }
command -v python3 >/dev/null 2>&1 || { echo "$SKIP"; exit 0; }
PROFILE="__PROFILE__"
case "$PROFILE" in __*) PROFILE="${1:-producer}" ;; esac

STATE_DIR="$HOME/Workspace/_studio/state"; mkdir -p "$STATE_DIR"
SF="$STATE_DIR/idle-$PROFILE.json"
JSON="$(hermes kanban list --json 2>/dev/null)" || { echo "$SKIP"; exit 0; }

printf '%s' "$JSON" | PROFILE="$PROFILE" WS="$HOME/Workspace" STATE="$SF" python3 -c '
import json, os, re, sys
SKIP = "{\"wakeAgent\": false}"
profile, ws, path = os.environ["PROFILE"], os.environ["WS"], os.environ["STATE"]
try:
    d = json.load(sys.stdin)
    tasks = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
except Exception:
    print(SKIP); sys.exit(0)

def owner(slug):
    if slug == "_studio": return "producer"
    try: txt = open(os.path.join(ws, slug, "00_project.md"), encoding="utf-8").read()
    except Exception: return None
    m = re.search(r"담당 프로필\s*[:：]\s*`?([A-Za-z0-9_-]+)", txt)
    return m.group(1) if m else "producer"

ACTIVE = {"triage", "todo", "ready", "running"}
by = {}
for t in tasks:
    ten = str(t.get("tenant") or "")
    st = str(t.get("status") or "")
    if not ten or st == "archived": continue
    by.setdefault(ten, []).append((str(t.get("id") or t.get("task_id") or ""), st, str(t.get("title") or "")))

try: state = json.load(open(path, encoding="utf-8"))
except Exception: state = None
first = state is None
state = state or {}
wake = []
for ten, items in sorted(by.items()):
    if owner(ten) != profile: continue
    done = sorted(i for i, st, _ in items if st == "done")
    active = [i for i, st, _ in items if st in ACTIVE]
    blocked = [ti for i, st, ti in items if st == "blocked"]
    key = str(len(done)) + ":" + (done[-1] if done else "")
    prev = state.get(ten)
    state[ten] = key
    if first or active or not done or prev == key: continue
    last = next((ti for i, st, ti in items if i == done[-1]), "")
    wake.append(f"- {ten}: 진행·대기 카드 0개, 완료 {len(done)}개 (최근: {last[:50]})" + (f", 막힌 카드 {len(blocked)}개" if blocked else ""))

tmp = path + ".tmp"
json.dump(state, open(tmp, "w", encoding="utf-8"), ensure_ascii=False, indent=1); os.replace(tmp, path)
if wake:
    print("보드가 멈춘 프로젝트:")
    print("\n".join(wake))
else:
    print(SKIP)
'
exit 0
