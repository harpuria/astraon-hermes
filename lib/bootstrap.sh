#!/bin/bash
# Astraon Ai Game Studio: 새 Mac에서 스튜디오를 처음 준비한다.
#   1) ~/Workspace/_studio/ 기본 폴더를 만든다 (이미 있으면 그대로 둔다)
#   2) 비공개 템플릿 3개를 맞춘다 (./astraon templates와 같음: 없으면 복제, 있으면 fast-forward로만 최신화)
#   3) 필요한 프로그램을 점검한다. ffmpeg만 없으면 Homebrew로 설치하고, 나머지는 점검만 한다
#   4) Hermes 프로필이 모두 있으면 SOUL.md·스킬을 적용하고 봇별 도구를 정리한다 (./astraon update와 같음, 재시작 제외)
# 여러 번 실행해도 안전하다. 삭제·덮어쓰기·강제 갱신을 하지 않고, 토큰이나 .env는 다루지 않는다.
# ffmpeg 자동 설치를 원하지 않으면 --no-ffmpeg.
#
# 사용법: ./astraon setup            실행
#         ./astraon setup --dry-run  무엇을 할지만 출력
#         ./astraon setup --no-install  4)를 건너뜀
#         ./astraon setup --no-ffmpeg   ffmpeg를 설치하지 않고 점검만
set -uo pipefail

DRY=0
DO_INSTALL=1
DO_FFMPEG=1
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --no-install) DO_INSTALL=0 ;;
    --no-ffmpeg) DO_FFMPEG=0 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "알 수 없는 옵션: $arg (--help 참고)"; exit 2 ;;
  esac
done

LIB="$(cd "$(dirname "$0")" && pwd)"; PKG="$(dirname "$LIB")"
. "$LIB/tool-policy.sh"
WS="$HOME/Workspace"
STUDIO="$WS/_studio"
TPL_DIR="$STUDIO/game-templates"
PROFILES="producer researcher game-designer systems-designer art-director engineer sound-director writer tech-qa"
GODOT_APP="/Applications/Godot.app/Contents/MacOS/Godot"

TODO=""      # CEO가 직접 할 일 (마지막에 출력)
todo() { TODO="${TODO}  - $1"$'\n'; }
run() { if [ "$DRY" = 1 ]; then echo "  (dry-run) $*"; else "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

if [ "$(uname -s)" != "Darwin" ]; then
  echo "이 스크립트는 macOS 전용입니다."; exit 1
fi
[ "$DRY" = 1 ] && echo "== dry-run: 실제로 바꾸는 것은 없습니다 =="

# ---------------------------------------------------------------- 1) 폴더
echo
echo "[1/4] 기본 폴더: $STUDIO"
for d in "$TPL_DIR" "$STUDIO/env-check"; do
  if [ -d "$d" ]; then
    echo "  있음: ${d#$HOME/}"
  else
    if [ "$DRY" = 1 ]; then echo "  만들 예정: ${d#$HOME/}"; else mkdir -p "$d" && echo "  만듦: ${d#$HOME/}"; fi
  fi
done
# 빈 폴더도 Git·백업에 남도록 .keep을 둔다
for d in "$STUDIO/env-check"; do
  [ -e "$d/.keep" ] || run touch "$d/.keep"
done

# ---------------------------------------------------------------- 2) 템플릿
echo
echo "[2/4] 게임 템플릿: ${TPL_DIR#$HOME/} (없으면 복제, 있으면 최신으로)"
UPD_ARGS=""; [ "$DRY" = 1 ] && UPD_ARGS="--dry-run"
if TEMPLATES_DIR="$TPL_DIR" "$LIB/update-templates.sh" $UPD_ARGS | sed 's/^/  /'; then :; else
  if have gh && gh auth status >/dev/null 2>&1; then
    todo "템플릿 일부를 처리하지 못함: 위 메시지 확인 후 ./astraon templates 다시 실행"
  else
    todo "템플릿이 비공개라 GitHub 로그인이 필요합니다: brew install gh → gh auth login → ./astraon setup 다시 실행"
  fi
fi

# ---------------------------------------------------------------- 3) 점검
echo
echo "[3/4] 필요한 프로그램 (ffmpeg만 자동 설치, 나머지는 점검만)"
check() { # 이름, 명령, 없을 때 할 일
  if have "$2"; then
    v="$("$2" --version 2>/dev/null | head -n 1)"
    [ -n "$v" ] || v="$("$2" -version 2>/dev/null | head -n 1)"
    echo "  OK   $1: $v"
  else
    echo "  없음 $1"; todo "$1 설치: $3"
  fi
}
check "Git" git "xcode-select --install"
check "GitHub CLI" gh "brew install gh (비공개 템플릿 복제용)"
check "Hermes" hermes "Hermes Agent 설치 안내를 따르세요"
check "Python 3" python3 "xcode-select --install"
# ffmpeg: engineer가 소리 파일 형식·음량을 맞출 때 쓴다. 없으면 Homebrew로 설치한다
if ! have ffmpeg && [ "$DO_FFMPEG" = 1 ]; then
  BREW="$(command -v brew || true)"
  [ -z "$BREW" ] && for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && BREW="$b" && break; done
  if [ -n "$BREW" ]; then
    echo "  설치 ffmpeg: brew install ffmpeg (몇 분 걸릴 수 있음)"
    if [ "$DRY" = 1 ]; then echo "  (dry-run) $BREW install ffmpeg"
    elif "$BREW" install ffmpeg; then hash -r; PATH="$(dirname "$BREW"):$PATH"
    else echo "  ffmpeg 설치 실패: 위 메시지 확인"; fi
  else
    echo "  Homebrew가 없어 ffmpeg를 설치하지 못함"
    todo "Homebrew 설치(https://brew.sh 안내의 한 줄 명령) 후 ./astraon setup 다시 실행 (ffmpeg 자동 설치)"
  fi
fi
check "ffmpeg" ffmpeg "brew install ffmpeg (사운드 반영용)"
# Git 작성자 (engineer 커밋에 필요). 비어 있으면 물어서 전역으로 설정한다
if have git; then
  gn="$(git config --global user.name 2>/dev/null)"; ge="$(git config --global user.email 2>/dev/null)"
  if [ -n "$gn" ] && [ -n "$ge" ]; then echo "  OK   Git 작성자: $gn <$ge>"
  elif [ "$DRY" != 1 ] && [ -t 0 ]; then
    [ -n "$gn" ] || { printf '  Git 작성자 이름 (커밋에 표시): '; read -r gn; }
    [ -n "$ge" ] || { printf '  Git 작성자 메일 (GitHub 메일 또는 noreply 주소): '; read -r ge; }
    if [ -n "$gn" ] && [ -n "$ge" ]; then
      git config --global user.name "$gn" && git config --global user.email "$ge" && echo "  설정 Git 작성자: $gn <$ge>"
    else echo "  건너뜀 Git 작성자"; todo "git config --global user.name \"<이름>\" && git config --global user.email \"<메일>\""; fi
  else
    echo "  없음 Git 작성자"; todo "git config --global user.name \"<이름>\" && git config --global user.email \"<메일>\""
  fi
fi
if have node; then
  nv="$(node -v)"
  nw="$(node_want)"
  if [ -z "$nw" ]; then echo "  확인 Node: $nv (템플릿 .nvmrc를 아직 읽지 못함)"
  else case "$nv" in
    "v$nw".*) echo "  OK   Node: $nv (템플릿 .nvmrc $nw)" ;;
    *) echo "  확인 Node: $nv (Phaser 템플릿 .nvmrc는 $nw.x)"; todo "Node $nw.x로 맞추기 (예: nvm install $nw)" ;;
  esac; fi
else
  echo "  없음 Node"; todo "Node 설치: 템플릿 .nvmrc 버전 (예: nvm install $(node_want))"
fi
if [ "$DRY" = 1 ]; then bash "$LIB/playwright-browsers.sh" --dry-run; else bash "$LIB/playwright-browsers.sh"; fi
if [ -x "$GODOT_APP" ] || have godot; then
  gbin="$GODOT_APP"; [ -x "$gbin" ] || gbin="$(command -v godot)"
  gv="$("$gbin" --version 2>/dev/null | head -n 1)"
  case "$gv" in
    4.7.2*) echo "  OK   Godot: $gv" ;;
    *) echo "  확인 Godot: $gv (4.7.2 기준)"; todo "Godot 4.7.2 Standard와 같은 버전 export templates 설치" ;;
  esac
else
  echo "  없음 Godot"; todo "Godot 4.7.2 Standard를 /Applications에 설치하고 export templates도 설치"
fi
cli_n=0
for c in codex claude; do
  if have "$c"; then cli_n=$((cli_n+1)); echo "  OK   $c CLI"; else echo "  없음 $c CLI (engineer 코딩용)"; fi
done
[ "$cli_n" -gt 0 ] || todo "engineer 코딩 CLI 설치: npm install -g @openai/codex → codex login (또는 npm install -g @anthropic-ai/claude-code → claude)"

# ---------------------------------------------------------------- 4) 프로필
echo
echo "[4/4] Hermes 프로필"
MISSING=""
for p in $PROFILES; do
  [ -d "$HOME/.hermes/profiles/$p" ] || MISSING="$MISSING $p"
done
EXTRA=""
for d in "$HOME"/.hermes/profiles/producer-*/; do
  [ -d "$d" ] && EXTRA="$EXTRA $(basename "$d")"
done
[ -n "$EXTRA" ] && echo "  추가 Producer:$EXTRA (producer 파일을 같이 적용)"
if [ -n "$MISSING" ]; then
  echo "  없는 프로필:$MISSING"
  for p in $MISSING; do todo "hermes profile create $p  (모델·키 설정 포함)"; done
  todo "프로필을 모두 만든 뒤 ./astraon setup 다시 실행 (또는 ./astraon update)"
fi
if [ "$DO_INSTALL" = 1 ] && [ -z "$MISSING" ]; then
  if [ "$DRY" = 1 ]; then
    echo "  (dry-run) SOUL·스킬 적용과 도구 정리 예정"
  else
    ASTRAON_QUIET=1 "$LIB/install.sh" | sed 's/^/  /'
    echo "  필요 없는 도구 끄기"
    ASTRAON_QUIET=1 "$LIB/apply-tools.sh"
    ASTRAON_QUIET=1 bash "$LIB/auto-recover.sh" on | sed 's/^/  /'
  fi
elif [ "$DO_INSTALL" = 1 ]; then
  echo "  프로필이 모두 있어야 SOUL·스킬을 적용합니다. 이번에는 건너뜁니다."
fi

# ---------------------------------------------------------------- 정리
echo
echo "== 남은 일 =="
if [ -n "$TODO" ]; then printf "%s" "$TODO"; fi
cat <<'EOF'
  - Producer에만 Discord 연결: ~/.hermes/profiles/producer/.env 에 봇 토큰,
    DISCORD_ALLOWED_USERS, DISCORD_ALLOWED_CHANNELS, DISCORD_HOME_CHANNEL (Git·Notion에 넣지 않기)
    팀원 8개는 Discord에 연결하지 않는다
  - 가이드 "처음 설치"의 모델·CLI·이미지·효과음·Kanban 설정
  - hermes gateway install && hermes gateway start (이미 돌고 있으면 hermes gateway restart --all)
  - ./astraon check 로 사전 점검 (결과: ~/Workspace/_studio/env-check/preflight_<시각>.md)
  - Producer 채널에서 /new 후 "환경 점검" (결과: env-check/result.md)
EOF
