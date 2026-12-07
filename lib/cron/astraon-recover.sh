#!/bin/bash
# Astraon Ai Game Studio: 일시 오류로 막힌 카드를 원인이 풀리면 다시 시작한다 (Hermes cron, 에이전트 없이 실행).
# - 막힌(blocked) 카드 중 사유가 사용량 한도·요청 한도·네트워크·시간 초과·서버 오류인 것만 다룬다.
#   인증(401/403)·결제·입력 대기·설치 필요 같은 사유는 건드리지 않는다(Producer와 CEO 몫).
# - 인터넷이 안 되면 아무것도 하지 않는다(시도 횟수도 세지 않는다).
# - 카드마다 10분, 20분, 40분, 1시간, 그 뒤로 1시간 간격으로 hermes kanban unblock. 24번(약 하루) 넘으면 멈추고 한 번 알린다.
# - 출력이 없으면 Discord에 아무것도 가지 않는다. 포기한 카드만 한 줄씩 출력한다(홈 채널로 감).
#
# cron이 ~/.hermes/profiles/producer/scripts/astraon-recover.sh 로 실행한다. 직접 실행: ./astraon recover run [--dry-run]
set -uo pipefail
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
command -v hermes >/dev/null 2>&1 || exit 0
command -v python3 >/dev/null 2>&1 || exit 0

DRY=0; VERBOSE=0
for a in "$@"; do case "$a" in --dry-run) DRY=1; VERBOSE=1 ;; -v|--verbose) VERBOSE=1 ;; esac; done

STATE_DIR="$HOME/Workspace/_studio/state"; LOG_DIR="$HOME/Workspace/_studio/logs"
mkdir -p "$STATE_DIR" "$LOG_DIR"
LOG="$LOG_DIR/kanban-recover.log"
# 로그가 1MB를 넘으면 마지막 2000줄만 남긴다
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG" | tr -d ' ')" -gt 1048576 ]; then tail -n 2000 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"; fi

# 동시에 두 번 돌지 않게 한다 (30분 넘은 잠금은 버린다)
LOCK="$STATE_DIR/kanban-recover.lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  if [ -n "$(find "$LOCK" -maxdepth 0 -mmin +30 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK" 2>/dev/null || exit 0; else exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT

DRY="$DRY" VERBOSE="$VERBOSE" STATE="$STATE_DIR/kanban-recover.json" LOG="$LOG" python3 - <<'PY'
import json, os, re, subprocess, sys, time, urllib.request

DRY = os.environ["DRY"] == "1"; VERBOSE = os.environ["VERBOSE"] == "1"
STATE, LOG = os.environ["STATE"], os.environ["LOG"]
now = time.time()
WAITS = [600, 1200, 2400, 3600]          # 그 뒤로는 1시간 간격
MAX_TRIES = 24
POISONED_MAX_TRIES = 3                   # 카드 영수증 고착(retained by owner)은 새 카드로 교체해야 풀리는 경우가 많아 조기 알림

def log(msg):
    line = time.strftime("%Y-%m-%d %H:%M:%S ") + msg
    if VERBOSE: print(line)
    if not DRY:
        with open(LOG, "a", encoding="utf-8") as f: f.write(line + "\n")

def hermes(*args, timeout=60):
    try:
        r = subprocess.run(["hermes"] + list(args), capture_output=True, text=True, timeout=timeout)
        return r.returncode, r.stdout, r.stderr
    except Exception as e:
        return 1, "", str(e)

def online():
    for url in ("https://discord.com/api/v10/gateway", "https://api.openai.com/v1/models"):
        try:
            urllib.request.urlopen(url, timeout=6); return True
        except urllib.error.HTTPError:
            return True          # 응답이 왔으면 인터넷은 된다 (401 등)
        except Exception:
            continue
    return False

TRANSIENT = re.compile(r"일시\s*오류|사용량\s*한도|한도\s*초과|요청\s*한도|네트워크|인터넷|연결\s*(실패|오류|끊)|시간\s*초과|"
    r"time[d ]?\s*out|timeout|rate[ _-]?limit|usage[ _-]?limit|too many requests|\b429\b|overload|\b529\b|\b50[0234]\b|"
    r"server error|service unavailable|bad gateway|connection (reset|refused|error|aborted|closed)|network|"
    r"ENOTFOUND|EAI_AGAIN|ECONNRESET|ETIMEDOUT|getaddrinfo|could not resolve|temporar|try again|"
    r"spawn_failed|rate_limited|\btransient\b|owner refused|retained by owner|execution unknown|stale_running|owner_admitted", re.I)
HARD = re.compile(r"\b40[13]\b|unauthori[sz]ed|forbidden|invalid (api )?key|인증|로그인|login|billing|결제|"
    r"payment|credit|insufficient_quota|model[_ ]not[_ ]found|needs_input|capability|dependency|결정|입력", re.I)
STRONG = re.compile(r"일시\s*오류|사용량\s*한도|usage[ _-]?limit|rate[ _-]?limit|\b429\b|rate_limited|\btransient\b|retained by owner|owner refused", re.I)
POISONED = re.compile(r"execution unknown|retained by owner|owner refused", re.I)

def reason_text(t):
    out = []
    def walk(o, key=""):
        if isinstance(o, dict):
            for k, v in o.items(): walk(v, str(k))
        elif isinstance(o, list):
            for v in o: walk(v, key)
        elif o is not None and re.search(r"reason|error|kind|block|exit|fail", key, re.I):
            out.append(str(o))
    walk(t)
    return " | ".join(out)

def is_transient(text):
    if not text or not TRANSIENT.search(text): return False
    if STRONG.search(text): return True       # 한도·일시 오류가 분명하면 403이 같이 있어도 일시 오류
    return not HARD.search(text)

try:
    state = json.load(open(STATE, encoding="utf-8"))
except Exception:
    state = {}

rc, out, err = hermes("kanban", "list", "--status", "blocked", "--json")
try:
    d = json.loads(out)
    tasks = d if isinstance(d, list) else (d.get("tasks") or d.get("items") or d.get("data") or [])
except Exception:
    log("목록 읽기 실패: " + (err or out)[:200]); sys.exit(0)
tasks = [t for t in tasks if str(t.get("status", "blocked")) == "blocked"]

gave_up = []; net = None; seen = set()
for t in tasks:
    tid = str(t.get("id") or t.get("task_id") or "")
    if not re.fullmatch(r"[A-Za-z0-9_.:-]+", tid): continue
    seen.add(tid)
    text = reason_text(t)
    if not text:
        _, show, _ = hermes("kanban", "show", tid, timeout=30)
        text = " | ".join(l for l in show.splitlines() if re.search(r"reason|block|error|kind|exit|사유|막힘|일시", l, re.I))
    title = str(t.get("title") or "")[:60]
    if not is_transient(text):
        if VERBOSE: log(f"건너뜀 {tid} {title} (일시 오류 아님)")
        continue
    s = state.get(tid, {"tries": 0, "first": now, "next": now + WAITS[0], "notified": False})
    s["last_seen"] = now
    state[tid] = s
    poisoned = bool(POISONED.search(text))
    cap = POISONED_MAX_TRIES if poisoned else MAX_TRIES
    if s["tries"] >= cap:
        if not s.get("notified"):
            gave_up.append((tid, title, poisoned)); s["notified"] = True
        continue
    if now < s["next"]:
        if VERBOSE: log(f"대기 {tid} {title} (다음 시도 {time.strftime('%H:%M', time.localtime(s['next']))})")
        continue
    if net is None: net = online()
    if not net:
        log("인터넷 안 됨: 이번에는 시도하지 않음"); break
    if DRY:
        log(f"(dry-run) unblock {tid} {title} — {text[:120]}"); continue
    rc, o, e = hermes("kanban", "unblock", tid)
    s["tries"] += 1
    s["next"] = now + (WAITS[s["tries"]] if s["tries"] < len(WAITS) else 3600)
    log(f"unblock {tid} {title} (시도 {s['tries']}/{cap}, rc={rc}) — {text[:120]}" + (f" 오류: {(e or o)[:120]}" if rc else ""))

# 이틀 넘게 안 보인 카드 기록은 지운다
for tid in list(state):
    if tid not in seen and now - state[tid].get("last_seen", now) > 172800: del state[tid]
if not DRY:
    tmp = STATE + ".tmp"
    json.dump(state, open(tmp, "w", encoding="utf-8"), ensure_ascii=False, indent=1); os.replace(tmp, STATE)

for tid, title, poisoned in gave_up:
    if poisoned:
        print(f"[자동 재시도 중단] {tid} {title} — 카드 실행 영수증 고착(retained by owner)이 3회 연속 반복돼요. `/kanban archive {tid}` 로 보관한 뒤 Producer에게 다시 만들어 달라고 보내 주세요.")
    else:
        print(f"[자동 재시도 중단] {tid} {title} — 일시 오류가 하루 넘게 계속돼요. 원인 확인 후 \"이 카드 다시 시작해줘\"라고 보내 주세요.")
PY
exit 0
