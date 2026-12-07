#!/bin/bash
# Astraon Ai Game Studio: 사전 점검. 아무것도 바꾸지 않고 결과를 마크다운 파일 하나로 남긴다.
#   프로그램 · 폴더와 템플릿 · Hermes 프로필(SOUL.md, 스킬, .env 키 이름, 설정) · 게이트웨이 · 프로젝트 저장소
# 키와 토큰 값은 절대 적지 않는다(.env는 키 이름이 있는지만 본다).
#
# 사용법: ./astraon check            ~/Workspace/_studio/env-check/preflight_<시각>.md 에 저장
#         ./astraon check <파일경로>  지정한 곳에 저장
set -uo pipefail

LIB="$(cd "$(dirname "$0")" && pwd)"; PKG="$(dirname "$LIB")"
SRC="$PKG/profiles"
HP="$HOME/.hermes/profiles"
STUDIO="$HOME/Workspace/_studio"
TEMPLATES="phaser-web-template godot-mobile-template godot-pc-template"
PROFILES="producer researcher game-designer systems-designer art-director engineer sound-director writer tech-qa"
GODOT_APP="/Applications/Godot.app/Contents/MacOS/Godot"
. "$LIB/tool-policy.sh"
STAMP="$(date +%Y%m%d-%H%M)"
OUT="${1:-$STUDIO/env-check/preflight_$STAMP.md}"

if [ "$(uname -s)" != "Darwin" ]; then echo "이 스크립트는 macOS 전용입니다."; exit 1; fi
mkdir -p "$(dirname "$OUT")" 2>/dev/null || { OUT="$PKG/preflight_$STAMP.md"; }

FAILS=""; WARNS=""; TODO=""; PLUGIN_NOTE=""
fail() { FAILS="${FAILS}- $1"$'\n'; }
warn() { WARNS="${WARNS}- $1"$'\n'; }
todo() { TODO="${TODO}- $1"$'\n'; }
have() { command -v "$1" >/dev/null 2>&1; }
# 출력에 혹시 섞인 긴 토큰 모양 문자열을 가린다
mask() { sed -E 's/[A-Za-z0-9_\.\-]{32,}/<가림>/g'; }
row() { printf '| %s | %s | %s |\n' "$1" "$2" "$3"; }

BODY="$(mktemp)"
{
echo "## 1. 프로그램"
echo
echo "| 항목 | 결과 | 근거 |"
echo "|---|---|---|"
for pair in "Git:git" "GitHub CLI:gh" "Hermes:hermes" "Python 3:python3" "ffmpeg:ffmpeg" "npm:npm"; do
  name="${pair%%:*}"; cmd="${pair##*:}"
  if have "$cmd"; then
    v="$("$cmd" --version 2>/dev/null | head -n 1 | mask)"; [ -n "$v" ] || v="$("$cmd" -version 2>/dev/null | head -n 1 | mask)"
    row "$name" "OK" "$v"
  else
    row "$name" "FAIL" "없음"; fail "$name 없음"
  fi
done
if have git; then
  gn="$(git config --global user.name 2>/dev/null)"; ge="$(git config --global user.email 2>/dev/null)"
  if [ -n "$gn" ] && [ -n "$ge" ]; then row "Git 작성자" "OK" "설정됨"
  else row "Git 작성자" "FAIL" "user.name/email 없음"; fail "Git 작성자 없음"; todo "./astraon setup (물어서 설정) 또는 git config --global user.name \"<이름>\" && git config --global user.email \"<메일>\""; fi
fi
if have gh; then
  if gh auth status >/dev/null 2>&1; then row "GitHub 로그인" "OK" "gh auth status 통과"; else row "GitHub 로그인" "FAIL" "로그인 안 됨"; fail "GitHub 로그인 안 됨"; todo "gh auth login"; fi
fi
if have node; then
  nv="$(node -v)"
  nw="$(node_want)"
  if [ -z "$nw" ]; then row "Node" "확인" "$nv (템플릿 .nvmrc를 읽지 못함)"
  else case "$nv" in "v$nw".*) row "Node" "OK" "$nv (.nvmrc $nw)" ;; *) row "Node" "FAIL" "$nv (템플릿 .nvmrc는 $nw.x)"; fail "Node $nv (템플릿 .nvmrc는 $nw.x)"; todo "Node $nw.x로 맞추기 (예: nvm install $nw)";; esac; fi
else row "Node" "FAIL" "없음"; fail "Node 없음"; fi
gbin=""; [ -x "$GODOT_APP" ] && gbin="$GODOT_APP"; [ -z "$gbin" ] && have godot && gbin="$(command -v godot)"
if [ -n "$gbin" ]; then
  gv="$("$gbin" --version 2>/dev/null | head -n 1)"
  case "$gv" in 4.7.2*) row "Godot" "OK" "$gv" ;; *) row "Godot" "FAIL" "$gv (4.7.2 필요)"; fail "Godot 버전 $gv";; esac
else row "Godot" "FAIL" "없음"; fail "Godot 없음"; fi
ET="$HOME/Library/Application Support/Godot/export_templates"
if ls -d "$ET"/4.7.2* >/dev/null 2>&1; then row "Godot export templates" "OK" "$(ls -d "$ET"/4.7.2* | xargs -n1 basename | tr '\n' ' ')"
else row "Godot export templates" "FAIL" "4.7.2 없음"; fail "Godot 4.7.2 export templates 없음"; fi
PW="$HOME/Library/Caches/ms-playwright"
if [ -d "$PW" ]; then row "Playwright 브라우저" "OK" "$(ls "$PW" | grep -E '^(chromium|firefox|webkit)' | tr '\n' ' ')"
else row "Playwright 브라우저" "확인" "캐시 폴더 없음 (환경 점검에서 다시 확인)"; warn "Playwright 브라우저 캐시 없음"; todo "./astraon browsers"; fi
cli_n=0
for c in codex claude; do
  if have "$c"; then cli_n=$((cli_n+1)); row "$c CLI" "OK" "$("$c" --version 2>/dev/null | head -n 1 | mask)"; else row "$c CLI" "없음" "engineer가 코딩에 쓰는 CLI (둘 중 하나 이상 필요)"; fi
done
[ "$cli_n" -gt 0 ] || fail "Codex CLI·Claude Code 둘 다 없음: npm install -g @openai/codex 후 codex login (또는 npm install -g @anthropic-ai/claude-code 후 claude)"
echo
echo "디스크 여유: $(df -h "$HOME" | awk 'NR==2{print $4}')"
echo

echo "## 2. 폴더와 템플릿"
echo
echo "| 항목 | 결과 | 근거 |"
echo "|---|---|---|"
for d in "$HOME/Workspace" "$STUDIO" "$STUDIO/game-templates" "$STUDIO/env-check"; do
  if [ -d "$d" ]; then row "${d#$HOME/}" "OK" "있음"; else row "${d#$HOME/}" "FAIL" "없음"; fail "${d#$HOME/} 없음"; todo "./astraon setup"; fi
done
for t in $TEMPLATES; do
  p="$STUDIO/game-templates/$t"
  if [ -d "$p/.git" ]; then
    row "템플릿 $t" "OK" "$(git -C "$p" rev-parse --short HEAD 2>/dev/null) · $(git -C "$p" log -1 --format=%cd --date=short 2>/dev/null)"
  else row "템플릿 $t" "FAIL" "없음"; fail "템플릿 $t 없음"; fi
done
if [ -f "$STUDIO/env-check/result.md" ]; then row "환경 점검 결과" "OK" "result.md $(date -r "$STUDIO/env-check/result.md" +%Y-%m-%d)"
else row "환경 점검 결과" "아직" "Producer 채널에서 \"환경 점검\" 전"; fi
echo
projects="$(find "$HOME/Workspace" -maxdepth 2 -name 00_project.md 2>/dev/null | wc -l | tr -d ' ')"
echo "프로젝트 수(00_project.md 기준): $projects"
echo

echo "## 3. Hermes 프로필"
echo
echo "| 프로필 | 폴더 | SOUL.md | 스킬 | .env 키 | 설정 | 도구·기본 스킬 |"
echo "|---|---|---|---|---|---|---|"
extra=""
for d in "$HP"/producer-*/; do [ -d "$d" ] && extra="$extra $(basename "$d")"; done
for p in $PROFILES $extra; do
  src="$p"; case "$p" in producer-*) src="producer";; esac
  dir="$HP/$p"
  if [ ! -d "$dir" ]; then
    row4="| $p | 없음 | - | - | - | - | - |"; echo "$row4"; fail "프로필 $p 없음"; todo "hermes profile create $p"; continue
  fi
  # SOUL.md: 패키지와 같은지 (Producer는 install.sh가 붙인 'This profile' 절을 빼고 비교)
  soul="없음"
  if [ -f "$dir/SOUL.md" ]; then
    if [ "$src" = "producer" ]; then
      if diff -q -B <(sed '/^## This profile$/,$d' "$dir/SOUL.md") "$SRC/producer/SOUL.md" >/dev/null 2>&1; then soul="패키지와 같음"; else soul="다름"; fi
      grep -q "Profile name: \`$p\`" "$dir/SOUL.md" || soul="$soul, 이름 절 없음"
    else
      if cmp -s "$dir/SOUL.md" "$SRC/$src/SOUL.md"; then soul="패키지와 같음"; else soul="다름"; fi
    fi
  fi
  case "$soul" in "패키지와 같음") ;; *) fail "$p SOUL.md: $soul"; todo "./astraon update";; esac
  # 스킬: 빠진 것 / 남은 것
  missing=""; extras=""; stale=""
  for s in "$SRC/$src"/skills/*/; do
    s="$(basename "$s")"
    if [ ! -f "$dir/skills/$s/SKILL.md" ]; then missing="$missing $s"
    elif ! diff -rq "$SRC/$src/skills/$s" "$dir/skills/$s" >/dev/null 2>&1; then stale="$stale $s"; fi
  done
  if [ -d "$dir/skills" ]; then
    for s in "$dir"/skills/*/; do [ -d "$s" ] || continue; s="$(basename "$s")"; [ -d "$SRC/$src/skills/$s" ] || extras="$extras $s"; done
  fi
  sk="OK"; [ -n "$missing" ] && { sk="빠짐:$missing"; fail "$p 스킬 빠짐:$missing"; todo "./astraon update"; }
  [ -n "$stale" ] && { [ "$sk" = "OK" ] && sk="" || sk="$sk / "; sk="${sk}패키지와 다름:$stale"; fail "$p 스킬이 패키지와 다름:$stale"; todo "./astraon update"; }
  [ -n "$extras" ] && sk="$sk / 그 밖:$extras"
  # .env: 키 이름만
  envs="없음"
  if [ -f "$dir/.env" ]; then
    envs=""
    keys="DISCORD_ALLOWED_USERS DISCORD_ALLOWED_CHANNELS DISCORD_HOME_CHANNEL"
    case "$p" in producer|producer-*) keys="DISCORD_[A-Z_]*TOKEN $keys";; sound-director) keys="ELEVENLABS_API_KEY";; *) keys="";; esac
    for k in $keys; do
      label="$k"; [ "$k" = "DISCORD_[A-Z_]*TOKEN" ] && label="Discord 토큰"
      if grep -qE "^[[:space:]]*(export[[:space:]]+)?$k=[^[:space:]]" "$dir/.env"; then envs="$envs ${label}✓"
      elif [ "$k" = "ELEVENLABS_API_KEY" ]; then envs="$envs ${label} 확인 못함"; warn "$p .env에 $label 없음 (플러그인이 키를 다른 곳에 저장했을 수 있음. 환경 점검의 사운드 카드로 확인)"
      else envs="$envs ${label}✗"; fail "$p .env에 $label 없음"; fi
    done
    [ -z "$keys" ] && envs="있음"
  else
    case "$p" in producer|producer-*) fail "$p .env 없음";; sound-director) warn "sound-director .env 없음 (ElevenLabs 키 위치 확인)";; esac
  fi
  # 설정: 값이 아니라 키가 있는지만
  conf="-"
  if [ -f "$dir/config.yaml" ]; then
    conf=""
    case "$p" in
      producer|producer-*)
        grep -q "free_response_channels" "$dir/config.yaml" && conf="$conf free_response_channels✓" || conf="$conf free_response_channels✗"
        grep -q "free_response_channels" "$dir/config.yaml" || fail "$p config.yaml에 free_response_channels 없음"
        if grep -v "disabled_toolsets" "$dir/config.yaml" | grep -q "kanban"; then conf="$conf kanban✓"
        else conf="$conf kanban확인"; warn "$p config.yaml에 kanban 도구 활성화가 보이지 않음"; todo "hermes -p $p tools enable kanban && hermes -p $p tools enable kanban --platform discord"; fi ;;
      art-director)
        if grep -qE "provider:[[:space:]]*['\"]?openai-codex" "$dir/config.yaml"; then conf=" image_gen openai-codex✓"; else conf=" image_gen openai-codex✗"; fail "art-director 이미지 제공자가 openai-codex(Codex 로그인)가 아님"; fi
        # Codex 로그인 흔적만 본다(토큰 값은 읽지 않음). 저장 위치가 다르면 '확인 못함'으로 남는다
        if [ -f "$dir/auth.json" ] && grep -q "openai-codex" "$dir/auth.json"; then conf="$conf Codex 로그인✓"; else conf="$conf Codex 로그인 확인 못함"; fi ;;
      engineer|tech-qa)
        if grep -qE "^[[:space:]]*deny:" "$dir/config.yaml"; then conf=" approvals.deny✓"
        else conf=" approvals.deny확인"; warn "$p config.yaml에 approvals.deny 안전장치가 보이지 않음 (가이드 10번 참고)"; fi ;;
      *) conf=" 있음" ;;
    esac
    if grep -qE "^[[:space:]]*cwd:" "$dir/config.yaml"; then conf="$conf cwd✓"
    else warn "$p config.yaml에 terminal.cwd가 보이지 않음"; todo "hermes -p $p config set terminal.cwd \"\$HOME/Workspace\""; fi
    if grep -q "max_in_progress" "$dir/config.yaml"; then conf="$conf $(grep -E 'max_in_progress(_per_profile)?:' "$dir/config.yaml" | tr -s ' ' | tr '\n' ' ')"; fi
  fi
  if [ "$p" = "sound-director" ]; then
    # pipefail 아래에서 `명령 | grep -q`는 grep이 먼저 끝나면 실패로 나오므로, 출력을 먼저 받아 둔 뒤 찾는다
    pl_out=""; have hermes && pl_out="$(hermes -p sound-director plugins list 2>&1 || true)"
    pl_dir="$(ls -d "$dir"/plugins/*elevenlabs* "$HOME"/.hermes/plugins/*elevenlabs* 2>/dev/null | head -n 1)"
    case "$pl_out" in
      *elevenlabs*) conf="${conf# } 효과음 플러그인✓" ;;
      *) if [ -n "$pl_dir" ]; then conf="${conf# } 효과음 플러그인✓(폴더 확인)"
         else conf="${conf# } 효과음 플러그인✗"; fail "sound-director에 elevenlabs-sound-effects 플러그인이 보이지 않음"; todo "hermes -p sound-director plugins install elevenlabs-sound-effects"
              PLUGIN_NOTE="$(printf '%s\n' "$pl_out" | head -n 15 | mask)"; fi ;;
    esac
  fi
  # 도구: config.yaml의 agent.disabled_toolsets가 tool-policy.sh와 맞는지 (apply-tools.sh가 쓰는 한 줄 형식)
  tl="확인 못함"
  line="$( [ -f "$dir/config.yaml" ] && grep -E '^[[:space:]]+disabled_toolsets:[[:space:]]*\[' "$dir/config.yaml" | head -n 1 )"
  if [ -z "$line" ]; then
    tl="끈 도구 없음✗"; warn "$p: 필요 없는 도구가 켜져 있음 (토큰 낭비)"; todo "./astraon tools"
  else
    have_off=" $(echo "$line" | sed -E 's/.*\[(.*)\].*/\1/' | tr -d "'\" " | tr ',' ' ') "
    on=""; for t in $(disabled_for "$p"); do case "$have_off" in *" $t "*) ;; *) on="$on $t";; esac; done
    bad=""; for t in $NEVER_OFF $(keep_for "$p"); do case "$have_off" in *" $t "*) bad="$bad $t";; esac; done
    tl="도구✓"
    [ -n "$on" ] && { tl="켜짐:$on"; warn "$p: 꺼야 할 도구가 켜져 있음:$on"; todo "./astraon tools"; }
    [ -n "$bad" ] && { tl="$tl / 꺼짐(필요):$bad"; fail "$p: 필요한 도구가 꺼져 있음:$bad"; todo "./astraon tools"; }
  fi
  # Hermes 기본 스킬: engineer는 codex·claude-code가 있어야 하고, 나머지는 정리(opt-out)했는지
  if keeps_bundled_skills "$p"; then
    for b in codex claude-code; do
      if [ -n "$(find "$dir/skills" -path "*/$b/SKILL.md" 2>/dev/null | head -n 1)" ]; then tl="$tl ${b}✓"; else tl="$tl ${b}✗"; fail "$p: 기본 스킬 $b 없음"; todo "hermes -p $p skills opt-in --sync"; fi
    done
  elif [ -f "$dir/.no-bundled-skills" ]; then tl="$tl 기본 스킬 정리✓"
  else tl="$tl 기본 스킬 있음(선택: ./astraon tools --skills)"
  fi
  echo "| $p | 있음 | $soul | $sk | ${envs# } | ${conf# } | $tl |"
done
echo
echo "추가 Producer:${extra:- 없음}"
if [ -n "$PLUGIN_NOTE" ]; then
  echo
  echo "sound-director 플러그인 목록 출력 (앞 15줄):"
  echo '```'; echo "$PLUGIN_NOTE"; echo '```'
fi
echo

echo "## 4. Hermes와 게이트웨이"
echo
GCFG="$HOME/.hermes/config.yaml"
if [ -f "$GCFG" ]; then
  echo "전역 Kanban 설정 (\`~/.hermes/config.yaml\`):"
  if grep -q "default_workdir" "$GCFG"; then echo "- default_workdir: 설정됨"
  else echo "- default_workdir: 없음"; warn "전역 config.yaml에 kanban.default_workdir가 없음 (임시 작업 폴더 삭제 위험)"; todo "hermes config set kanban.default_workdir \"\$HOME/Workspace\""; fi
  if grep -qE "auto_decompose:[[:space:]]*false" "$GCFG"; then echo "- auto_decompose: false"
  else echo "- auto_decompose: 확인 필요"; warn "전역 config.yaml에 kanban.auto_decompose: false가 보이지 않음"; todo "hermes config set kanban.auto_decompose false"; fi
  if grep -q "dispatch_profiles" "$GCFG"; then
    if grep -E "dispatch_profiles" "$GCFG" | grep -q '"producer"'; then
      echo "- dispatch_profiles: 설정됨 (producer 포함)"
      warn "전역 config.yaml의 kanban.dispatch_profiles에 producer가 포함되어 있음 (워커 팀원 8개만 두는 것을 권장)"
    else echo "- dispatch_profiles: 설정됨 (워커 전용)"; fi
  else echo "- dispatch_profiles: 기본값(전체)"; fi
  echo
fi
if have hermes; then
  echo '```'
  echo "\$ hermes profile list"
  (hermes profile list 2>&1 | head -n 30 | mask) || true
  echo
  echo "\$ hermes gateway status"
  (hermes gateway status 2>&1 | head -n 30 | mask) || echo "(이 명령이 없거나 실패)"
  echo '```'
  echo
  echo "자동 재개 예약 (cron):"
  for d in "$HP"/producer "$HP"/producer-*; do
    [ -d "$d" ] || continue; p="$(basename "$d")"; jobs="$(hermes -p "$p" cron list 2>/dev/null || true)"
    want="astraon-idle"; [ "$p" = producer ] && want="astraon-recover astraon-idle"
    for j in $want; do
      if printf '%s' "$jobs" | grep -q "$j"; then echo "- $p $j: 있음"
      else echo "- $p $j: 없음"; warn "$p 자동 재개 예약($j) 없음 → ./astraon recover (안 되면 Discord에서 \"자동 재개 켜줘\")"; fi
    done
  done
else
  echo "Hermes가 없어 확인하지 못함"
fi
echo

echo "## 5. 프로젝트 저장소"
echo
if [ -x "$STUDIO/tools/project-git.sh" ]; then echo "- Producer용 저장소 도구: 있음 (\`_studio/tools/project-git.sh\`)"
else echo "- Producer용 저장소 도구: 없음"; fail "_studio/tools/project-git.sh 없음"; todo "./astraon update"; fi
echo
echo "| 프로젝트 | 저장소 | 브랜치 | 원격 | 안 올린 커밋 | 마지막 커밋 |"
echo "|---|---|---|---|---|---|"
np=0
for d in "$HOME/Workspace"/*/; do
  d="${d%/}"; slug="$(basename "$d")"
  [ "$slug" = "_studio" ] && continue
  [ -f "$d/00_project.md" ] || continue
  np=$((np+1))
  if [ -d "$d/04_build/game/.git" ]; then
    printf '| %s | 예전 구조 | - | - | - | - |\n' "$slug"
    warn "$slug: 게임 폴더에 따로 Git이 있는 예전 구조 (\"푸시해줘\"를 받으면 Producer가 합침)"
    continue
  fi
  if [ ! -d "$d/.git" ]; then
    printf '| %s | 없음 | - | - | - | - |\n' "$slug"
    warn "$slug: 저장소 없음 (Producer가 첫 Git 작업 때 만듦)"
    continue
  fi
  br="$(git -C "$d" branch --show-current 2>/dev/null)"; [ -n "$br" ] || br="(분리됨)"
  [ "$br" = "dev" ] || warn "$slug: 브랜치가 dev가 아님 ($br)"
  last="$(git -C "$d" log -1 --format=%cr 2>/dev/null)"; [ -n "$last" ] || last="커밋 없음"
  if [ -z "$(git -C "$d" remote 2>/dev/null)" ]; then
    printf '| %s | 있음 | %s | 없음 | - | %s |\n' "$slug" "$br" "$last"
    warn "$slug: 원격 없음 (Discord에서 \"저장소 만들어줘\")"
  elif git -C "$d" rev-parse -q --verify "origin/$br" >/dev/null 2>&1; then
    ahead="$(git -C "$d" rev-list --count "origin/$br..$br" 2>/dev/null || echo "?")"
    pushed="$(git -C "$d" log -1 --format=%cr "origin/$br" 2>/dev/null)"
    printf '| %s | 있음 | %s | 있음 (올린 것: %s) | %s | %s |\n' "$slug" "$br" "$pushed" "$ahead" "$last"
    [ "$ahead" != "?" ] && [ "$ahead" -ge 20 ] && warn "$slug: 안 올린 커밋 ${ahead}개 (Discord에서 \"푸시해줘\")"
  else
    printf '| %s | 있음 | %s | 있음 (아직 안 올림) | 전부 | %s |\n' "$slug" "$br" "$last"
    warn "$slug: 원격에 아직 한 번도 올리지 않음 (Discord에서 \"푸시해줘\")"
  fi
done
[ "$np" = 0 ] && echo "| (프로젝트 없음) | | | | | |"
echo
} > "$BODY"

{
echo "# Astraon 사전 점검 결과"
echo
echo "- 시각: $(date '+%Y-%m-%d %H:%M') · macOS $(sw_vers -productVersion 2>/dev/null) · $(uname -m)"
echo "- 패키지: $PKG"
echo "- 이 파일에는 키·토큰 값이 없습니다(.env는 키 이름 유무만)."
echo
echo "## 요약"
echo
if [ -n "$FAILS" ]; then echo "**문제 $(printf '%s' "$FAILS" | grep -c '^-')개**"; echo; printf '%s' "$FAILS"; else echo "**문제 없음**"; fi
echo
if [ -n "$WARNS" ]; then echo "확인 필요:"; echo; printf '%s' "$WARNS"; echo; fi
if [ -n "$TODO" ]; then echo "할 일:"; echo; printf '%s' "$TODO" | awk '!seen[$0]++'; echo; fi
cat "$BODY"
} > "$OUT"
rm -f "$BODY"

echo "저장: $OUT"
[ -n "$FAILS" ] && echo "문제 $(printf '%s' "$FAILS" | grep -c '^-')개 (파일의 요약 참고)" || echo "문제 없음"
