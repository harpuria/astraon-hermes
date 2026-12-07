# Astraon Ai Game Studio — 스튜디오 구축 가이드

> 원본은 Claude Docs 문서다(https://claude.ai/code/artifact/b72d79d9-7daa-4866-a2a8-b65035c6f06f). 이 파일은 그 사본이라, 원본을 크게 고친 뒤에는 다시 내보내 갱신한다.

Oct 20, 2026 · @YHH

## 한눈에

| 항목 | 내용 |
| --- | --- |
| 무엇 | 조사·기획·아트·사운드·문구·개발·검증은 봇 팀이 Kanban 카드로 하고, CEO는 판단하고 플레이만 한다 |
| 팀 | Producer 1개 + 팀원 8개. Discord에는 Producer만 연결한다 |
| CEO가 하는 일 | `#ceo-지시`에 지시 → G1·스타일 결재 → 플레이하고 느낀 대로 피드백 → 가끔 "정리해줘" |
| 기준 | Hermes Agent 0.23(2026-12), macOS. 확인하지 못한 설정은 "추측"으로 표시. 설치·제공자 연결·Discord 앱 생성은 Notion "Hermes 설정 관련 정리" |

자세한 표와 설정은 [참고](reference.md), CEO용 문서 양식은 [양식](forms.md)에 있다.

## 전체 흐름

> 그림: 작업 흐름 · G1 후 빌드까지 — [원본 문서](https://claude.ai/code/artifact/b72d79d9-7daa-4866-a2a8-b65035c6f06f) 참고

> 그림: Kanban 카드 흐름 · 지시에서 보고까지 — [원본 문서](https://claude.ai/code/artifact/b72d79d9-7daa-4866-a2a8-b65035c6f06f) 참고

| 단계 | 일어나는 일 | CEO |
| --- | --- | --- |
| G1 (멈춤) | 조사 → 컨셉 2\~3안과 목업. 초기 컨셉 문서를 넘기면 점검 결과만 확인 | 안 선택, 디자인 원칙 3\~5줄 확정 |
| 스타일 | 앵커 후보가 온다. 첫 빌드 에셋이 이 선택을 기다린다 | 앵커 선택 |
| 첫 플레이 | Producer가 카드 11\~12장을 한 번에 이어 두고, 아트·UI·문구가 들어간 첫 빌드가 나온다 | "플레이 가능"이 오면 플레이 |
| 빌드 반복 | 피드백마다 수정 빌드. 빌드마다 tech-qa 검증이 옆에서 돈다 | 느낀 대로 피드백 |
| G2 (선택) | 같은 확인 항목이 계속 "아니오"면 계속·방향 전환·중단을 묻는다. 작업은 멈추지 않는다 | 고르기 |
| 정리 | 기획팀이 DEVLOG를 보고 문서를 실제 게임에 맞춘다 | "정리해줘" |
| 출시 준비 | 스토어 규격·이미지·소개 문구·개인정보처리방침 등 초안, 전체 검증 | 업로드·심사 제출 |

자리를 비울 때는 "컨셉은 네가 골라"를 덧붙이면 Producer가 추천안으로 정하고 첫 플레이까지 멈추지 않는다.

## Discord에서 쓰는 말

`#ceo-지시`에 멘션 없이 쓴다. 양식은 선택이고, 자유롭게 써도 Producer가 같은 방식으로 처리한다.

| 이렇게 말하면 | 일어나는 일 |
| --- | --- |
| "모바일 1버튼 게임 만들고 싶어" / 문서 첨부 + "이 문서로 시작해줘" | 새 프로젝트(영문 이름부터) → 조사·컨셉 → G1 |
| 플레이 피드백 | 바꿀 것이 분명하면 바로 수정 빌드, "지루해" 같은 느낌은 기획자가 원인을 짚은 뒤 수정 빌드, 말투면 문구 수정 |
| "상태?", "내가 할 일 있어?" | 할 일부터 현황 한 메시지 (밀린 결재·보고가 있으면 그것부터 처리) |
| "버그 고쳐줘" | 버그 목록을 심각도 순으로 수정 |
| "사운드 넣었어" / "점프 소리 별로야" | 넣은 음악 반영 / 그 소리 다시 만들기 |
| "정리해줘" · "회고해줘" | 기획 문서 갱신 · 회고와 개선 제안 1\~3개 |
| "환경 점검 해줘" | 팀원 8개가 도구를 시험하고 결과표를 보낸다 |
| "템플릿 업데이트 반영해줘" · "문구 정리해줘" | 템플릿 부분만 올림 · 코드 속 문구를 writer에게 넘김 |
| "출시 준비하자" | 출시 준비 카드 묶음 |
| "Codex로 해" / "Claude Code로 해" | 그 카드(또는 프로젝트)의 코딩 도구 지정 |
| "저장소 만들어줘" · "푸시해줘" · "PR 올려줘" · "머지해줘" | Git 원격 작업 (아래 "프로젝트와 Git") |
| "카드 삭제해줘" | 대상 목록과 그대로 보낼 `/kanban archive …` 한 줄 |

자동 재개 예약이 없다고 나오면 "자동 재개 켜줘". 보드를 직접 볼 때는 `/kanban list` · `/kanban show <ID>` · `/kanban unblock <ID>` · `/kanban archive <ID>…`.

## 팀

| 봇 | 맡는 일 | 모델 (추론 기본 high) |
| --- | --- | --- |
| producer | 카드 분해·배정·검수, CEO 보고, Git 원격 작업 | GPT 6.1 Terra |
| researcher | 시장·경쟁작 조사, 공식 문서·스토어 규격 확인 (웹은 이 봇만) | DeepSeek V4.1 Flash 1017 |
| game-designer | 컨셉, 코어 루프, 디자인 원칙, 첫 빌드 범위, 화면 흐름, GDD | GPT 6.1 Sol |
| systems-designer | 규칙과 수치 (CSV가 유일한 기준) | GPT 6.1 Terra |
| art-director | 목업, 스타일 가이드, 게임·스토어 이미지 | Claude 5.5 Sonnet |
| sound-director | 사운드 목록, 효과음은 직접 생성, 음악·음성은 프롬프트 | GPT 6.1 Terra |
| writer | 플레이어가 읽는 모든 문구와 영어 번역 | Claude·Gemini 중간급 이상 |
| engineer | 모든 빌드 카드. 코드는 Codex·Claude Code가 쓰고 검토·빌드·테스트·커밋 | Claude 5.5 Opus (Medium) |
| tech-qa | 빌드마다 검증 묶음을 돌리고 결과를 그대로 보고 | Claude 5.5 Haiku |

기획 문서는 기획팀만 고치고, engineer는 `04_build/game/`에만 쓴다. 바뀐 것은 DEVLOG에 남고 "정리해줘" 때 문서에 반영된다.

## 스튜디오 구축 가이드

1. Host Mac 한 대에서만 구동.
   1. Mac 에서 기본 작업 환경(brew, git 등) 설치는 링크 참조(<https://app.notion.com/p/MacOS-37c2c40ad16880af9c72fa19b6d64f6a>)
   2. `caffeinate -dis`로 잠자기 막기. 이어서 개발 도구 준비: `git config --global user.name "<이름>"`·`user.email "<메일>"`, `gh auth login`(푸시용), Godot 4.7.2 실행 → Editor → Manage Export Templates → 설치. Playwright 브라우저(`npx playwright install chromium firefox webkit`)는 첫 Phaser 프로젝트가 생기면 Producer가 안내한다.
   3. Hermes Agent (Desktop App) 설치

      ```bash
      # 설치 후 1차 점검 과 게이트웨이 설치 미리 해두면 좋다
      hermes doctor
      hermes gateway install
      
      # Basic PATH
      # ~/.hermes/
      
      # 전역 설정 파일
      # ~/.hermes/config.yaml : 사용 AI 모델, 터미널, 압축, 메모리 한도, 툴셋 등 설정
      # ~/.hermes/.env : 민감한 보안 정보(API키, 봇 토큰, 비밀번호)와 환경변수 관리
      # ~/.hermes/auth.json : OAuth 인증 크레덴셜 저장 파일
      # ~/.hermes/SOUL.md : Hermes Agent 기본 페르소나 지침
      
      # Bot(profile)별 환경변수 및 설정 파일
      # ~/.hermes/profiles/[이름]/.env
      # ~/.hermes/profiles/[이름]/config.yaml
      
      # 설정 관련 CLI
      hermes config       # config 확인
      hermes config edit  # config 수정
      hermes config check # update 후 점검
      ```
2. **프로필 생성.** 생성 시`--clone`은 쓰지 않는다.

```bash
# 기본 프로필 9종 생성 (복사한 뒤 터미널에서 그대로 실행)
hermes profile create producer --description "CEO 지시를 카드로 나눠 배정하고 결과를 검수해 보고. 직접 작업하지 않음"
hermes profile create researcher --description "시장·경쟁작·장르 조사와 공식 문서 확인. 모든 수치·사실에 출처"
hermes profile create game-designer --description "컨셉, 코어 루프, 디자인 원칙, 첫 빌드 범위, UI 와이어프레임, GDD"
hermes profile create systems-designer --description "규칙과 수치: 성장·경제·보상 공식, 수치표 CSV"
hermes profile create art-director --description "컨셉 목업과 게임 에셋, 스타일 가이드"
hermes profile create engineer --description "빌드 카드로 게임 개발: 코드 작성·실행·테스트, 에셋 반영"
hermes profile create sound-director --description "사운드 목록, 효과음 생성(ElevenLabs), 음악·음성 프롬프트"
hermes profile create tech-qa --description "빌드마다 검증 묶음을 돌리고 결과를 그대로 보고. 고치거나 재미를 판단하지 않음"
hermes profile create writer --description "게임 안팎의 모든 문구(대사·사건·선택지·엔딩·UI·소개문)와 번역. 무엇이 일어나는지는 바꾸지 않음"
```

3. **스튜디오 셋업**

```bash
# 스튜디오 셋업 실행해서 시작 전 미흡한 부분이 있는지 확인 후 보완 점검 할 것
git clone https://github.com/harpuria/astraon-hermes ~/astraon-hermes
cd ~/astraon-hermes && ./astraon setup
```

4. **프로필 ****모델 선택**
   - Desktop App > Settings(톱니바퀴 아이콘) -> Model -> Main Model -> 각 모델 선택해서 Provider, Model, Reasoning 선택
   - Producer 압축 관련 설정 (아래 내용을 터미널에 입력)

```bash
# 압축 도달 조건, 압축용 모델 공급자, 압축용 모델
hermes -p producer config set compression.threshold_tokens 50000
hermes -p producer config set auxiliary.compression.provider openai-codex
hermes -p producer config set auxiliary.compression.model gpt-6-luna

# Engineer 압축 (긴 카드만 압축되게 넉넉히. 압축 뒤에는 카드·git log·DEVLOG를 다시 읽고 이어 감)
hermes -p engineer config set compression.threshold_tokens 80000
hermes -p engineer config set auxiliary.compression.provider openai-codex
hermes -p engineer config set auxiliary.compression.model gpt-6-luna
```

5. **이미지** (art-director).
   - Desktop App -> Capabilities -> art-director 선택 -> tools -> image\_generation 활성화 및 선택 -> 공급자 선택 (기본: Codex Auth)
   - (위에서 tools 까지 동일) -> Vision / Image Analysis 활성화
   - fal.ai 도 선택 가능하나 Flux2 기본 모델의 퀄리티가 썩 좋지 못해서 추천하지 않음
6. **효과음 (BGM은 프롬프트)** (sound-director, ElevenLabs 유료 플랜 권장).

```bash
hermes -p sound-director plugins install elevenlabs-sound-effects
hermes -p sound-director config set ELEVENLABS_API_KEY <키>
hermes -p sound-director plugins list   # elevenlabs-sound-effects가 enabled인지

# 추후 필요시 elevenlabs-sound 도 추가하면 됨 (미리 추가해도 되고..)
```

7. **Discord**  설정
   1. Discord 개발자 센터, 앱 내 설정은 링크 참조 (<https://app.notion.com/p/Hermes-3f92c40ad168807dafb5f71ae45b20f7>)
8. **Producer 프로필 Discord 값** (Producer만). Notion 절차대로 토큰과 `DISCORD_ALLOWED_USERS`(본인)를 넣고 아래를 추가한다. 채널 알림은 "모든 메시지"로 둔다. 이 `.env`에는 **이 Producer 자신의 채널만** 넣는다. 사람마다 Producer를 하나씩 둘 때도 각자 자기 프로필 `.env`에 자기 봇 토큰·사용자·채널만 넣고, 서로의 채널은 넣지 않는다(넣으면 한 채널에서 두 봇이 답한다. 참고 탭 '스튜디오 사용자 추가').

```bash
# producer 가 여러개 인경우 각각의 .env 를 수정해주면 됨
# ~/.hermes/profiles/producer/.env
DISCORD_ALLOWED_CHANNELS=<채널 ID>
DISCORD_HOME_CHANNEL=<채널 ID>
```

```yaml
# producer 가 여러개 인경우 각각의 .config.yaml 를 수정해주면 됨
# ~/.hermes/profiles/producer/config.yaml
discord:
  require_mention: true
  free_response_channels: "<채널 ID>"
  allow_mentions: { everyone: false, roles: false }
  free_response_auto_thread: true    # 지시마다 스레드 생성 (기본값 false)
display:
  memory_notifications: "off"
  platforms:
    discord:
      tool_progress: "off"
      interim_assistant_messages: false
      long_running_notifications: false
      busy_ack_detail: false
```

9. **Kanban 관련 설정과**** 작업 위치.**
   1. Desktop App Side Menu 에서 Kanban 메뉴 활성화 (Capabilities → Plugins → Kanban 활성화)
   2. Producer의 Kanban 도구 및 Discord Kanban 도구 활성화

      ```bash
      hermes -p producer tools enable kanban
      hermes -p producer tools enable kanban --platform discord
      ```
   3. Producer의 Kanban 상세 설정

```bash
# 작업 폴더를 정하지 않은 카드의 결과물이 완료 후 지워지지 않게 ("not a recognized config key" 경고가 떠도 저장됨, 정상)
hermes config set kanban.default_workdir /Users/<사용자>/Workspace

# 봇 하나가 동시에 여러 카드를 돌려 비용이 튀는 것 방지
hermes config set kanban.max_in_progress_per_profile 1

# 스튜디오 전체 동시 실행 상한
hermes config set kanban.max_in_progress 4

# 카드 시작을 빠르게 (기본 60초)
hermes config set kanban.dispatch_interval_seconds 15

# triage 카드 자동 분해 끄기 (분해는 Producer만)
hermes config set kanban.auto_decompose false

# 카드를 받는 프로필 지정
hermes config set kanban.dispatch_profiles '["producer","researcher","game-designer","systems-designer","art-director","engineer","sound-director","tech-qa","writer"]'   # 안 되면 config.yaml에 직접

# 모든 프로필 각 터미널 시작 폴더를 Workspace 로 맞추기
for p in producer researcher game-designer systems-designer art-director engineer sound-director tech-qa writer; do
  hermes -p $p config set terminal.cwd /Users/<사용자>/Workspace
done
```

10. **engineer 안전장치.** YOLO나 `approvals.mode: off`는 쓰지 않는다. 정상 작업이 막히면 해당 줄만 지운다.

```yaml
# ~/.hermes/profiles/engineer/config.yaml
approvals:
  deny: ["*.hermes*", "*.ssh*", "*.env*", "*security find-*", "*git push*", "*sudo *"]
```

11. **게이트웨이 시작과 점검.**

```bash
hermes gateway install && hermes gateway start
hermes gateway status          # Serves 목록에 9개 (Producer를 추가하면 그만큼 더)
cd ~/astraon-hermes && ./astraon check   # 사전 점검 (아무것도 바꾸지 않음)
```

마지막으로 `#ceo-지시`에 "환경 점검 해줘"를 보낸다. FAIL과 CEO가 할 일이 한 메시지로 온다.

12. Producer 추가 시 설정
    1. 모델은 Desktop App 에서 직접 설정

```bash
# 추가 Producer가 있는 경우 (예시: producer-ii)
hermes profile create producer-ii --description "사용자의 지시를 카드로 나눠 배정하고 결과를 검수해 보고. 직접 작업하지 않음"

# 토큰 압축 설정
hermes -p producer-ii config set compression.threshold_tokens 50000
hermes -p producer-ii config set auxiliary.compression.provider openai-codex
hermes -p producer-ii config set auxiliary.compression.model gpt-6-luna

# ~/.hermes/profiles/producer-ii/.env
# Discord BOT 도 별도로 생성해서 BOT TOKEN과 추가 사용자의 Discord ID를 넣어줌 (Desktop APP)
DISCORD_ALLOWED_CHANNELS=<채널 ID>
DISCORD_HOME_CHANNEL=<채널 ID>

# ~/.hermes/profiles/producer-ii/config.yaml
discord:
  require_mention: true
  free_response_channels: "<채널 ID>"
  allow_mentions: { everyone: false, roles: false }
  free_response_auto_thread: true    # 지시마다 스레드 생성 (기본값 false)
display:
  memory_notifications: "off"
  platforms:
    discord:
      tool_progress: "off"
      interim_assistant_messages: false # "작성 중" 같은 시작 한 줄 표기여부
      long_running_notifications: true # 오래걸리는 경우 알림
      busy_ack_detail: false

# 칸반 설정
hermes -p producer-ii tools enable kanban
hermes -p producer-ii tools enable kanban --platform discord

# producer-n 이 추가되면 여기에도 추가해줘야 함
hermes config set kanban.dispatch_profiles '["producer","researcher","game-designer","systems-designer","art-director","engineer","sound-director","tech-qa","writer","producer-ii"]'   # 안 되면 config.yaml에 직접

# 모든 프로필 각 터미널 시작 폴더를 Workspace 로 맞추기
# producer-n 이 추가되면 여기에도 추가해줘야 함 
for p in producer researcher game-designer systems-designer art-director engineer sound-director tech-qa writer producer-ii; do
  hermes -p $p config set terminal.cwd /Users/<사용자>/Workspace
done

# ./astraon update 로 soul, skill, tools 재정리
cd ~/astraon-hermes && git pull && ./astraon update
```

## 관리 명령

패키지 폴더(`~/astraon-hermes`, 저장소 harpuria/astraon-hermes)에서 `./astraon <명령>`. 평소에는 `update` 하나만 쓴다. 각 명령 뒤에 `--help`.

| 명령 | 언제 |
| --- | --- |
| `update` | 새 패키지를 받을 때마다(`git pull` 뒤). SOUL·스킬 적용 + 도구 정리 + 자동 재개 예약 + 게이트웨이 재시작(돌고 있는 카드가 있으면 먼저 묻는다). 끝나면 Discord에서 `/new` |
| `setup` | 새 Mac에서 처음 한 번 |
| `check` | 뭔가 이상할 때. 결과는 `_studio/env-check/`에 |
| `templates` | 게임 템플릿 3개를 최신으로 (fast-forward만) |
| `cards` | 카드 보기·보관 (`archive`가 기본으로 보드 전체, 확인 후) |
| `clean` | 디스크가 찰 때. 다시 만들 수 있는 빌드·검증 산출물만 지운다 (`--deep`은 node\_modules 등까지) |
| `backup` | 주 1회나 큰 변경 전. Hermes 환경(프로필·설정·키)을 zip으로, 게이트웨이를 잠시 멈추고 \_studio/backup/에 최근 5개 보관 |

설정 파일(`.env`, `config.yaml`)은 건드리지 않고, 바꾸기 전 파일은 `~/.hermes/astraon-backups/`에 남는다. Finder로 profiles 폴더를 덮어쓰지 않는다. 멈춘 작업 자동 재개(한도·네트워크로 막힌 카드 재시작, 밀린 결재·보고 처리)는 `update`가 켜고, `./astraon recover status`로 확인한다.

## 프로젝트와 Git

```
~/Workspace/
├─ _studio/            공통: game-templates/, env-check/, tools/
└─ <프로젝트>/          예: sky-hop (영문 소문자·숫자·하이픈)
   ├─ 00_project.md, 06_decisions.md, 05_playtest.md   Producer 기록
   ├─ 00_inbox/        CEO가 넘긴 원본
   ├─ 01_research/     조사
   ├─ 02_design/       살아 있는 기획 문서 (각 문서 맨 위 "한눈에"만 읽으면 된다)
   └─ 04_build/game/   게임 코드, DEVLOG.md
```

- 프로젝트 폴더 하나가 **Git 저장소 하나**(브랜치 `dev`, `main`은 PR로만). Producer가 만들 때 `git init`하고, engineer가 기능마다 게임 폴더를 커밋하고 카드 끝에 문서 스냅샷을 남긴다.
- 원격 작업은 CEO가 말할 때만 Producer가 한다: "저장소 만들어줘", "푸시해줘", "PR 올려줘", "머지해줘". 강제 푸시·pull·rebase는 하지 않는다. Mac에서 `gh auth login`이 되어 있어야 한다.
- 다른 PC에서는 `git clone -b dev <주소>` 한 번으로 문서와 코드를 받는다. Kanban 보드와 봇 기억은 옮겨지지 않는다.

50MB 넘는 파일은 커밋에서 자동으로 빠지고 Producer가 `.gitignore`에 넣을지 Git LFS로 올릴지 묻는다. "상태?"에 안 올린 커밋 수가 나오고, 7일이 지나거나 20개가 넘으면 "푸시해줘"를 권한다. `./astraon check`에도 프로젝트별 저장소 상태가 나온다.

## 꼭 알아둘 것

- **보고**: Producer는 결재·꼭 필요한 질문·풀 수 없는 막힘·플레이 가능·완료만 보낸다. 10줄 이내, 결론 먼저. 카드 완료·막힘은 Hermes가 `✔`·`⏸`로 따로 알린다.
- **막힘**: 팀원은 도구·키·입력이 없을 때만 멈추고, 나머지는 부분 완료로 넘긴다. CEO에게 올라오는 막힘은 돈·계정·설치·디자인 원칙 충돌뿐이다. 사용량 한도·네트워크로 막힌 카드는 풀리면 자동으로 다시 시작하고, 하루 넘게 안 풀리면 한 번 알린다.
- **플레이 가능**: 빌드마다 실행 방법, 이번에 확인할 것, 스크린샷이 온다. 웹 빌드는 Mac에서 `tools/play_web.command`를 열고, 같은 Wi-Fi의 휴대폰에서 창에 뜬 주소로 연다. 스크린샷·파일이 Discord에 안 올라오고 로그에 `'NoneType' object has no attribute 'File'`이 보이면 Hermes 첨부 버그다: Discord `adapter_media.py`에 `import discord` 한 줄을 넣고 게이트웨이 재시작(`hermes update` 뒤 다시).
- **에셋**: 앵커를 고르면 스타일이 잠긴다. 이미지는 래스터만(SVG·코드 그림 금지), 카드당 생성 20회.
- **사운드**: 효과음은 자동으로 만들어져 들어가고, 음악·음성은 프롬프트를 받아 직접 만든 뒤 "사운드 넣었어". 빌드는 소리를 기다리지 않는다.
- **비용**: 상위 모델은 engineer와 `[컨셉]` 카드에만. 동시 실행 4개, 봇당 1개. 세션 중 모델을 바꾸지 않는다(캐시가 깨진다).
- **보안**: 키·토큰은 프로필 `.env`에만(Git·Notion 금지). 프로필은 샌드박스가 아니다. Kanban 대시보드를 `0.0.0.0`으로 열지 않는다.

## 첫 사이클 확인

작은 게임 하나로 끝까지 돌려 본다.

1. 지시 → "접수" 한 줄 뒤 G1이 오는지
2. G1에 답하면 카드 11\~12장이 생기고, 앵커를 고른 뒤 첫 빌드가 아트·문구를 넣은 채 오는지
3. "플레이 가능"을 휴대폰에서 열 수 있는지, "기록 복사"를 Discord에 붙이면 저장되는지
4. 구체적인 피드백은 질문 없이 수정되고, "지루해"는 원인 분석을 거쳐 수정되는지
5. "정리해줘" 뒤 `gdd.md`와 CSV가 실제 게임과 맞는지

볼 것: G1→첫 플레이와 피드백→다음 플레이까지 걸린 시간·비용, 결재 외 질문 수, DEVLOG의 `[가정]` 수(많으면 `first_build.md` 보강).

## 백업과 다른 Mac

- Hermes 환경: `./astraon backup` (주 1회 또는 큰 변경 전). zip에 키가 들어 있으니 다른 곳에 올리지 않는다.
- 프로젝트: Discord에서 "푸시해줘".
- 새 Mac: `hermes import <백업.zip>` → 저장소 clone, Node·Godot 설치 → 사용자 이름이 다르면 `terminal.cwd`와 절대경로 수정 → 기존 Mac 게이트웨이를 멈춘 뒤 `hermes gateway install`·`start`.
- `~/.hermes`는 iCloud 같은 동기화 폴더에 두지 않는다.
