#!/bin/bash
# Astraon Ai Game Studio: 프로필별 도구(toolset) 정책. apply-tools.sh와 preflight.sh가 함께 읽는다.
# 여기만 고치면 두 스크립트가 같이 바뀐다.

# 모든 봇에서 끄는 후보 전체 (kanban, skills, file은 절대 넣지 않는다)
ALL_OFF="web search terminal code_execution browser image_gen vision delegation clarify todo memory session_search cronjob tts video video_gen x_search computer_use discord discord_admin"
# 어떤 경우에도 끄면 안 되는 것
NEVER_OFF="kanban skills file"

# 프로필별로 켜 둘 것 (ALL_OFF에서 빠지는 것)
keep_for() {
  case "$1" in
    producer|producer-*) echo "memory vision session_search cronjob terminal" ;;   # terminal: 넘겨받은 파일 보관·폴더 만들기·Git(repo-sync)
    researcher)          echo "web search" ;;
    game-designer)       echo "vision" ;;                                           # 대표의 참고 이미지·목업·스크린샷 보기
    art-director)        echo "image_gen vision terminal" ;;                        # terminal: 생성 이미지를 프로젝트로 옮기기만
    sound-director)      echo "terminal" ;;                                         # terminal: 생성 효과음을 프로젝트로 옮기기만
    engineer|tech-qa)    echo "terminal" ;;
    *)                   echo "" ;;
  esac
}

# 프로필별로 끌 목록 (공백 구분)
disabled_for() {
  local keep out t k skip
  keep="$(keep_for "$1") $NEVER_OFF"
  [ "${PRODUCER_NO_CRON:-0}" = 1 ] && case "$1" in producer|producer-*) keep="${keep/cronjob/}";; esac
  out=""
  for t in $ALL_OFF; do
    skip=0; for k in $keep; do [ "$t" = "$k" ] && skip=1; done
    [ $skip = 0 ] && out="$out $t"
  done
  echo "${out# }"
}

# Hermes 기본 스킬을 남길 프로필 (engineer만 codex·claude-code 사용)
keeps_bundled_skills() { case "$1" in engineer) return 0;; *) return 1;; esac; }

# Node 기준 버전: Phaser 템플릿의 .nvmrc (예: 26, v26.1.0). 읽지 못하면 확인만 한다
node_want() { local f="$HOME/Workspace/_studio/game-templates/phaser-web-template/.nvmrc" v=""; [ -f "$f" ] && v="$(head -n 1 "$f" | tr -d ' v\r')"; v="${v%%.*}"; case "$v" in ''|*[!0-9]*) echo "" ;; *) echo "$v" ;; esac; }
