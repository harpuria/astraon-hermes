#!/bin/bash
# Astraon Ai Game Studio: Phaser 템플릿이 쓰는 Playwright 버전의 브라우저(Chromium·Firefox·WebKit)를 Mac에 한 번 설치한다.
# 브라우저는 ~/Library/Caches/ms-playwright/ 에 버전별로 저장되어 모든 프로젝트·점검 복사본이 같이 쓴다.
# 이미 있으면 몇 초 만에 끝난다. 템플릿의 Playwright 버전이 바뀌면 그 버전 것만 새로 받는다(수백 MB).
# setup과 templates가 자동으로 실행한다. 직접: ./astraon browsers [--dry-run]
set -uo pipefail
DRY=0; for a in "$@"; do case "$a" in --dry-run) DRY=1 ;; -h|--help) sed -n '2,5p' "$0"; exit 0 ;; esac; done
TPL="${TEMPLATES_DIR:-$HOME/Workspace/_studio/game-templates}/phaser-web-template"

command -v npx >/dev/null 2>&1 || { echo "  없음 Playwright 브라우저: npx(Node)가 없어 건너뜀"; exit 0; }
[ -f "$TPL/package.json" ] || { echo "  건너뜀 Playwright 브라우저: Phaser 템플릿이 아직 없음"; exit 0; }

# 템플릿이 고정한 정확한 버전 (package-lock 우선, 없으면 package.json)
VER="$(TPL="$TPL" python3 - <<'PY' 2>/dev/null
import json, os, re
t = os.environ["TPL"]
try:
    lock = json.load(open(os.path.join(t, "package-lock.json")))
    for k in ("node_modules/playwright-core", "node_modules/playwright", "node_modules/@playwright/test"):
        v = lock.get("packages", {}).get(k, {}).get("version")
        if v: print(v); raise SystemExit
except SystemExit: raise
except Exception: pass
pkg = json.load(open(os.path.join(t, "package.json")))
for sec in ("devDependencies", "dependencies"):
    for k in ("@playwright/test", "playwright"):
        v = pkg.get(sec, {}).get(k)
        if v: print(re.sub(r"^[^0-9]*", "", v)); raise SystemExit
PY
)"
[ -n "$VER" ] || { echo "  건너뜀 Playwright 브라우저: 템플릿에서 Playwright를 쓰지 않음"; exit 0; }

if [ "$DRY" = 1 ]; then echo "  (dry-run) npx -y playwright@$VER install chromium firefox webkit"; exit 0; fi
echo "  Playwright $VER 브라우저 확인·설치 (처음이면 몇 분)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
if (cd "$TMP" && npx -y "playwright@$VER" install chromium firefox webkit >"$TMP/log" 2>&1); then
  echo "  OK   Playwright 브라우저 ($VER)"
else
  echo "  실패 Playwright 브라우저: $(grep -m1 -iE 'error|fail' "$TMP/log" || tail -n 1 "$TMP/log")"
  echo "       다시: ./astraon browsers"
fi
exit 0
