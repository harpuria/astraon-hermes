# Astraon Ai Game Studio — 스튜디오 구축 가이드

최종 갱신: 2026-12-07 · @YHH

## 한눈에

| 항목 | 내용 |
| --- | --- |
| 무엇 | 조사·기획·아트·사운드·문구·개발·검증은 봇 팀이 Kanban 카드로 하고, CEO는 판단하고 플레이만 한다 |
| 팀 | Producer 1개 + 팀원 8개. Discord에는 Producer만 연결한다 |
| CEO가 하는 일 | `#ceo-지시`에 지시 → G1(1차 방향)·스타일(앵커) 결재 → 플레이하고 느낀 대로 피드백 → 가끔 "정리해줘" |
| 기준 | Hermes Agent 0.23(2026-12), macOS. 확인하지 못한 설정은 "추측"으로 표시. 상세 화면 캡처는 Notion "Hermes 설정 관련 정리" 참고 |

자세한 표와 설정은 [참고](reference.md), CEO용 문서 양식은 [양식](forms.md)에 있다.

## 전체 흐름

### 작업 흐름 · G1에서 첫 플레이 및 전체 검증까지

```mermaid
flowchart LR
  Start["CEO 첫 지시 또는 초기 문서"] --> Path{"시작 경로"}
  Path -->|"아이디어 지시"| R["조사 (가볍게)"]
  R --> C["[컨셉] 2~3안"]
  C --> M1["[이미지] 안별 목업"]
  M1 --> G1A["G1 결재: 안 + 원칙 확정"]
  G1A --> ST["[에셋:스타일] 앵커 후보"]
  ST --> Pick["CEO: 앵커 선택"]

  Path -->|"초기 컨셉 문서"| CC["[상세] 컨셉 점검"]
  CC --> M2["[이미지] 목업"]
  M2 --> ST2["[에셋:스타일] 앵커 후보"]
  ST2 --> G1B["G1 확인 결재: 컨셉 + 앵커 동시 확정"]

  G1A --> Scope["[상세] 첫 빌드 범위 + UI 흐름"]
  G1A --> Num["[상세] 첫 빌드 수치 CSV"]
  G1A --> Boot["[빌드:준비] 템플릿 복사"]
  G1B --> Scope
  G1B --> Num
  G1B --> Boot

  Scope --> Wire["[상세] 와이어프레임·GDD (병렬)"]
  Scope --> Txt["[문구] 첫 빌드 문구 (한·영)"]
  Scope --> Sfx["[사운드:제작] 효과음 + BGM 프롬프트 (병렬)"]
  Scope --> FBA["[에셋:첫 빌드] 캐릭터·UI·배경"]
  Pick --> FBA
  G1B --> FBA

  Scope --> Build["[빌드] 첫 플레이"]
  Num --> Build
  Boot --> Build
  Txt --> Build
  FBA --> Build

  Build --> Play["Discord: 플레이 가능 보고"]
  Build --> V1["[검증] 첫 플레이 (빠른)"]
  V1 --> Tools["[빌드] 검증·기록 도구"]
  Tools --> V2["[검증] 첫 전체 검사"]
```

### Kanban 카드 흐름 · 피드백에서 빌드 레인·검증 worktree·보고까지

```mermaid
flowchart TD
  CEO["CEO (#ceo-지시 피드백·지시)"] --> Prod["Producer (카드 분해·배정·검수)"]
  Prod -->|"접수 한 줄"| CEO

  Prod -->|"구체적 수정"| Fix["[빌드:수정] (engineer 레인)"]
  Prod -->|"느낌 피드백 (지루해 등)"| Crit["[상세] 피드백 해석 (game-designer)"]
  Crit --> Fix
  Prod -->|"말투·대사 수정"| Word["[문구] (writer)"]
  Word --> WordIn["[빌드:문구 반영] (engineer 레인)"]

  Fix --> Smoke["Engineer: 빌드 + Chromium 스모크 + 커밋"]
  WordIn --> Smoke

  Smoke -->|"완료 알림"| PlayMsg["Producer → CEO: 플레이 가능 + 스크린샷"]
  Smoke -->|"커밋 해시 전달"| QA["[검증] (tech-qa, 별도 qa_worktree에서 병렬 실행)"]

  QA -->|"통과"| Silent["다음 플레이 가능에 검증: 통과 표기"]
  QA -->|"실패 (최대 2회 수정)"| QAFix["[빌드:수정] 검증 실패 수정 → 지속 실패 시 알려진 문제 등록"]

  Recover["자동 재개 cron (15분 recover / 30분 idle)"] -.->|"한도·네트워크 복구 시 unblock / 밀린 결재 전송"| Prod
```

| 단계 | 일어나는 일 | CEO |
| --- | --- | --- |
| G1 (멈춤) | 조사 → 컨셉 2\~3안과 목업. 초기 컨셉 문서를 넘기면 컨셉 점검·목업·앵커 후보가 한 번에 온다 | 안 선택(초기 문서는 컨셉 확인 + 앵커 선택), 디자인 원칙 3\~5줄 확정 |
| 스타일 | (컨셉 2\~3안 경로만) 스타일 가이드와 앵커(화풍 기준 이미지) 후보가 온다. 첫 빌드 에셋이 이 선택을 기다린다 | 앵커 선택 |
| 첫 플레이 | Producer가 카드 11\~12장(글이 이끄는 게임은 스토리 체인 5장 추가)을 한 번에 이어 두고, 아트·UI·문구가 들어간 첫 빌드가 나온다. 첫 보고에 유형 기준(UI·배경·아이템) 확인이 함께 온다 | "플레이 가능"이 오면 플레이 |
| 빌드 반복 | 피드백마다 수정 빌드(화면이 바뀌면 engineer가 Chromium 스모크 검사를 먼저 통과). 빌드마다 tech-qa 검증이 옆에서 돌고, 5번째 빌드마다 전체 검증과 회고 알림이 온다 | 느낀 대로 피드백 |
| G2 (선택) | 같은 핵심 확인 항목이 계속 "아니오"면 계속·방향 전환·중단(Gate 2)을 묻는다. 진행 중인 작업은 멈추지 않는다 | 고르기 |
| 정리 | 기획팀이 DEVLOG를 보고 문서를 실제 게임에 맞춘다 | "정리해줘" |
| 출시 준비 | 스토어 규격·이미지·소개 문구·개인정보처리방침 등 초안, 전체 검증 | 업로드·심사 제출 |

자리를 비울 때는 "컨셉은 네가 골라"를 덧붙이면 Producer가 추천안으로 정하고 첫 플레이까지 멈추지 않는다.

## Discord에서 쓰는 말

`#ceo-지시`에 멘션 없이 쓴다. 양식은 선택이고, 자유롭게 써도 Producer가 같은 방식으로 처리한다. 새 피드백·새 지시는 이전 스레드 답글 대신 `#ceo-지시` 본 채널에 새 메시지로 쓰면 새 스레드가 열려 Producer 누적 토큰이 크게 줄어든다(프로젝트 맥락은 파일에 남으므로 이전 대화 기록이 없어도 된다).

| 이렇게 말하면 | 일어나는 일 |
| --- | --- |
| "모바일 1버튼 게임 만들고 싶어" / 문서 첨부 + "이 문서로 시작해줘" | 새 프로젝트(영문 슬러그 확정 뒤 카드 생성 — `"sky-hop으로 시작해줘"`처럼 영문 이름을 함께 적으면 바로 시작) → 조사·컨셉(`"깊게"`, `"넓게"` 지정 가능) → G1 |
| 플레이 피드백 | 바꿀 것이 분명하면 바로 수정 빌드(작은 수정은 경량 처리), "지루해" 같은 느낌은 기획자가 원인을 짚은 뒤 수정 빌드, 말투면 문구 수정 |
| "상태?", "내가 할 일 있어?", "전체 현황" | 할 일부터 현황 한 메시지 (밀린 결재·보고가 있으면 그것부터 처리. `"전체 현황"`은 대표 `producer`에서 다른 담당자 프로젝트까지 조회) |
| "버그 고쳐줘" | 버그 목록을 심각도 순으로 수정 |
| "사운드 넣었어" / `"사운드 <id>"` + 파일 첨부 / "점프 소리 별로야" | 넣은 음악 반영 / 다른 기기에서 첨부한 소리를 `inbox/`에 저장 / 그 소리 다시 만들기 |
| "정리해줘" · "회고해줘" | 기획 문서 갱신 · 회고와 개선 제안 1\~3개 |
| "환경 점검 해줘" · "환경 점검 다시" | 팀원 8개가 도구를 시험하고 결과표를 보낸다 (`다시`는 실패한 봇만 재점검) |
| "템플릿 업데이트 반영해줘" · "문구 정리해줘" · "사건 더 만들어줘" | 템플릿 부분만 올림 · 코드 속 문구를 writer에게 넘김 · 글 중심 게임의 사건 묶음 추가 |
| "출시 준비하자" | 출시 준비 카드 묶음 |
| "Codex로 해" / "Claude Code로 해" / "Sonnet으로 코딩해" | 그 카드(또는 프로젝트)의 코딩 CLI·코딩 모델 지정 |
| "저장소 만들어줘" · `"저장소 연결해줘 <주소>"` · "푸시해줘" · "PR 올려줘" · "머지해줘" | Git 원격 작업 (아래 "프로젝트와 Git") |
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
| engineer | 모든 빌드 카드. 코드는 Codex·Claude Code가 쓰고(코딩 모델 분리, 작은 카드는 경량·직접 수정) 검토·빌드·테스트·커밋 | Claude 5.5 Opus (Medium) |
| tech-qa | 코드·에셋 빌드마다 검증 묶음(`tools/verify`)을 직접 돌리고 결과를 그대로 보고(CLI 한도 소모 없음) | Claude 5.5 Haiku |

기획 문서는 기획팀만 고치고, engineer는 `04_build/game/`에만 쓴다. 바뀐 것은 DEVLOG에 남고 "정리해줘" 때 문서에 반영된다.

## 스튜디오 구축 가이드

1. **Mac 기본 환경과 개발 도구 준비** (Mac 한 대에서만 구동).
   1. Mac 기본 작업 환경(Xcode Command Line Tools `xcode-select --install`, Homebrew 설치) 상세 화면은 Notion 링크 참조(<https://app.notion.com/p/MacOS-37c2c40ad16880af9c72fa19b6d64f6a>).
   2. 잠자기 방지 및 필수 도구 준비:
      - 잠자기 막기: 별도 터미널 탭에 `caffeinate -dis`를 켜 둔다(창을 닫으면 풀린다).
      - Git·GitHub: `git config --global user.name "<이름>"` · `user.email "<메일>"`(비워 두면 `./astraon setup`이 물어서 설정), `brew install gh && gh auth login`(**비공개 게임 템플릿 3개 복제**와 원격 푸시에 필수).
      - 엔진·런타임: Node.js(`nvm` 권장, Phaser 템플릿 `.nvmrc` 메이저 버전에 맞춤), Godot **4.7.2**(`/Applications/Godot.app`에 설치 후 실행 → Editor → Manage Export Templates → 설치). `ffmpeg`와 Playwright 브라우저(템플릿 버전의 Chromium·Firefox·WebKit)는 3번 `./astraon setup`이 자동으로 설치한다.
      - 코딩 CLI(`engineer` 코딩용 필수, 둘 중 하나 이상 설치 및 로그인):
        ```bash
        npm install -g @openai/codex && codex login          # Codex (ChatGPT 구독 로그인)
        npm install -g @anthropic-ai/claude-code && claude    # Claude Code (처음 실행 시 로그인)
        codex login status; claude auth status                # 로그인 상태 확인
        ```
   3. Hermes Agent (Desktop App) 설치 및 1차 점검:
      ```bash
      hermes doctor
      ```
      - 주요 경로 참고 (`~/.hermes/`):
        - 전역 설정: `config.yaml`(모델·터미널·압축·툴셋), `.env`(민감한 키·토큰), `auth.json`(OAuth 인증), `SOUL.md`(기본 페르소나)
        - 프로필별 설정: `~/.hermes/profiles/<이름>/.env`, `~/.hermes/profiles/<이름>/config.yaml`
        - 설정 확인·점검 CLI(필요할 때만 실행): `hermes config`(확인), `hermes config edit`(에디터로 수정), `hermes config check`(업데이트 후 점검)

2. **프로필 생성.** 생성 시 `--clone`은 쓰지 않는다.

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

# engineer에 Hermes 기본 스킬 codex, claude-code가 보이는지 확인
hermes -p engineer skills list
```

3. **스튜디오 셋업** (`~/Workspace/_studio/` 생성, 비공개 템플릿 3개 복제, `ffmpeg`·Playwright 브라우저 설치, Git 작성자 확인, 9개 프로필 SOUL·스킬 적용 및 불필요한 도구 비활성화, 자동 재개 예약까지 한 번에 수행한다).

```bash
git clone https://github.com/harpuria/astraon-hermes ~/astraon-hermes
cd ~/astraon-hermes
./astraon setup --dry-run   # (선택) 무엇을 할지 먼저 확인
./astraon setup
./astraon tools --skills    # (권장, 확인에 y) engineer 외 8개 봇의 안 쓰는 기본 스킬 목록(약 3K 토큰) 정리
```

   마지막에 출력되는 `== 남은 일 ==`(Node `.nvmrc` 버전 불일치 등)이 있으면 안내대로 맞춘다.

4. **프로필 모델 선택**
   - Desktop App → Settings(톱니바퀴 아이콘) → Model → Main Model에서 프로필별로 Provider, Model, Reasoning을 선택한다.
   - 전역 및 Producer·Engineer 압축 설정 (터미널에 입력):

```bash
# 전역 기본 압축용 모델 (긴 기획·아트·검증 카드가 압축될 때도 비싼 메인 모델 대신 보조 모델을 쓰게 함)
hermes config set auxiliary.compression.provider openai-codex
hermes config set auxiliary.compression.model gpt-6-luna

# Producer 압축 도달 조건 및 압축 모델
hermes -p producer config set compression.threshold_tokens 50000
hermes -p producer config set auxiliary.compression.provider openai-codex
hermes -p producer config set auxiliary.compression.model gpt-6-luna

# Engineer 압축 (긴 카드만 압축되게 넉넉히. 압축 뒤에는 카드·git log·DEVLOG를 다시 읽고 이어 감)
hermes -p engineer config set compression.threshold_tokens 80000
hermes -p engineer config set auxiliary.compression.provider openai-codex
hermes -p engineer config set auxiliary.compression.model gpt-6-luna
```

5. **이미지** (`art-director`).
   - 스튜디오 점검(`check`·`환경 점검`)은 이미지 공급자가 **`openai-codex`(Codex 로그인)** 인지 확인한다(fal.ai의 Flux2 기본 모델은 품질이 아쉽고 점검 기준도 `openai-codex` 고정이다).
   - Desktop App → Capabilities → `art-director` 선택 → Tools → `image_generation` 활성화 및 공급자 `Codex Auth` 선택 → `Vision / Image Analysis` 활성화.
   - 터미널 CLI로 설정·재인증할 때:
     ```bash
     hermes -p art-director auth add openai-codex
     hermes -p art-director tools enable vision
     ```

6. **효과음 (BGM·음성은 프롬프트)** (`sound-director`, 상업용은 ElevenLabs 유료 플랜 권장).
   - 제한 API 키(Scoped Key)를 쓸 때는 `"Sound Effects"` 권한을 켜야 한다. 음악·음성은 `sound-director`가 직접 생성하지 않고 프롬프트만 작성한다.

```bash
hermes -p sound-director plugins install elevenlabs-sound-effects
hermes -p sound-director config set ELEVENLABS_API_KEY <키>
hermes -p sound-director plugins list   # elevenlabs-sound-effects가 enabled인지 확인
```

7. **Discord 설정**
   1. 상세 화면은 Notion 링크 참조(<https://app.notion.com/p/Hermes-3f92c40ad168807dafb5f71ae45b20f7>). 핵심 체크리스트:
      - **Developer Portal (`discord.com/developers/applications`)**: 새 Application 생성 → **Bot** 탭에서 토큰 발급(`Reset Token`, Producer `.env`에 저장) 및 **`MESSAGE CONTENT INTENT` 활성화**(끄면 멘션 없는 `#ceo-지시` 글을 읽지 못함).
      - **서버 초대**: **OAuth2 → URL Generator**에서 Scopes `bot`, Permissions `View Channels` · `Send Messages` · `Create Public Threads` · `Send Messages in Threads` · `Attach Files` · `Read Message History` 체크 후 생성된 URL로 본인 서버에 초대.
      - **숫자 ID 확인**: Discord 앱 **사용자 설정 → 고급 → 개발자 모드** 활성화 → 본인 프로필 우클릭 `사용자 ID 복사`(`DISCORD_ALLOWED_USERS`), `#ceo-지시` 채널 우클릭 `채널 ID 복사`(18\~19자리 숫자).
8. **Producer 프로필 Discord 값** (Producer만 연결하고 팀원 8개는 연결하지 않는다). Notion 절차대로 봇 토큰과 `DISCORD_ALLOWED_USERS`(본인 사용자 ID)를 넣고 아래를 추가한다. 채널 알림은 "모든 메시지"로 둔다.
   - `<채널 ID>` 자리에는 `#ceo-지시` 같은 채널 이름이 아니라 **18\~19자리 숫자 ID**(Discord 설정 → 고급 → 개발자 모드 켜기 → 채널 우클릭 → `채널 ID 복사`)를 넣는다.
   - 이 `.env`에는 **이 Producer 자신의 채널만** 넣는다. 사람마다 Producer를 하나씩 둘 때도 각자 자기 프로필 `.env`에 자기 봇 토큰·사용자·채널만 넣고, 서로의 채널은 넣지 않는다(넣으면 한 채널에서 두 봇이 함께 답한다. [참고](reference.md) '스튜디오 사용자 추가').

```bash
# Producer가 여러 개인 경우 각각의 .env를 수정한다
# ~/.hermes/profiles/producer/.env
DISCORD_ALLOWED_CHANNELS=<채널 ID>
DISCORD_HOME_CHANNEL=<채널 ID>
```

```yaml
# Producer가 여러 개인 경우 각각의 config.yaml을 수정한다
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

9. **Kanban 설정과 작업 위치.**
   1. Desktop App 왼쪽 메뉴에서 Kanban 활성화 (Capabilities → Plugins → Kanban 활성화).
   2. Producer의 Kanban 도구 활성화 (`cron` 플랫폼 권한은 `./astraon setup`·`update`가 자동으로 켠다):
      ```bash
      hermes -p producer tools enable kanban
      hermes -p producer tools enable kanban --platform discord
      ```
   3. 전역 Kanban 디스패처 설정 및 프로필별 터미널 시작 폴더 (`"$HOME/Workspace"`는 그대로 실행하면 `/Users/<계정>/Workspace` 절대경로로 저장된다):

```bash
# 작업 폴더를 정하지 않은 카드의 결과물이 완료 후 지워지지 않게 ("not a recognized config key" 경고가 떠도 저장됨, 정상)
hermes config set kanban.default_workdir "$HOME/Workspace"

# 봇 하나가 동시에 여러 카드를 돌려 비용이 튀는 것 방지
hermes config set kanban.max_in_progress_per_profile 1

# 스튜디오 전체 동시 실행 상한
hermes config set kanban.max_in_progress 4

# 카드 시작을 빠르게 (기본 60초)
hermes config set kanban.dispatch_interval_seconds 15

# triage 카드 자동 분해 끄기 (분해는 Producer만)
hermes config set kanban.auto_decompose false

# 카드를 실행할 워커 프로필 8개 지정 (Producer는 카드를 만들고 완료·막힘 알림만 받으므로 제외 — 실수로 자기 앞 카드를 만들어도 실행되지 않게 차단)
hermes config set kanban.dispatch_profiles '["researcher","game-designer","systems-designer","art-director","engineer","sound-director","tech-qa","writer"]'   # 안 되면 ~/.hermes/config.yaml에 직접

# 모든 프로필의 터미널 시작 폴더를 Workspace로 맞추기
for p in producer researcher game-designer systems-designer art-director engineer sound-director tech-qa writer; do
  hermes -p "$p" config set terminal.cwd "$HOME/Workspace"
done
```

10. **`engineer` · `tech-qa` 안전장치.** YOLO나 `approvals.mode: off`는 쓰지 않는다. 정상 작업이 막히면 해당 줄만 지운다. (`tech-qa`는 CLI 샌드박스 대신 Hermes 터미널에서 직접 검증을 돌리므로 커밋·설치·삭제 금지 규칙을 함께 걸어 둔다.)

```yaml
# ~/.hermes/profiles/engineer/config.yaml
approvals:
  deny: ["*.hermes*", "*.ssh*", "*.env*", "*security find-*", "*git push*", "*sudo *"]
```

```yaml
# ~/.hermes/profiles/tech-qa/config.yaml
approvals:
  deny: ["*.hermes*", "*.ssh*", "*.env*", "*security find-*", "*git commit*", "*git push*", "*npm install*", "*npm ci*", "*rm -rf*", "*sudo *"]
```

11. **게이트웨이 시작과 점검.**

```bash
hermes gateway install && hermes gateway start
cd ~/astraon-hermes && ./astraon recover   # 자동 재개 cron 예약 확인·등록
hermes gateway status                      # 게이트웨이 동작 및 연결 프로필 확인
cd ~/astraon-hermes && ./astraon check     # 사전 점검 (아무것도 바꾸지 않음)
```

마지막으로 `#ceo-지시`에 "환경 점검 해줘"를 보낸다. FAIL 항목과 CEO가 할 일이 한 메시지로 온다.

12. **Producer 추가 시 설정** (사용자 추가: `producer-ii`, `producer-iii` …)
    - 프로필 이름은 반드시 **소문자 로마 숫자(`producer-ii`, `producer-iii`, `producer-iv` …)** 형식으로 만든다(`producer-2` 같은 이름은 `./astraon update`가 건너뛴다).
    - 모델은 Desktop App에서 `producer`와 같게 직접 설정한다.
    - 유료 서비스·API 추가, 계정·키·설치, 환경 점검, `_studio/` 변경, 출시는 스튜디오 대표(`producer`) 전용이며, 각 Producer는 `00_project.md`의 `담당 프로필`이 자기인 프로젝트만 다룬다.
    - 두 사람이 동시에 진행하면 전역 `kanban.max_in_progress_per_profile: 2`, `kanban.max_in_progress: 6`을 권장한다(`tech-qa` 검증은 이 값과 무관하게 스튜디오 전체에서 한 번에 하나씩 돈다).

```bash
# 추가 Producer 생성 (예시: producer-ii)
hermes profile create producer-ii --description "사용자의 지시를 카드로 나눠 배정하고 결과를 검수해 보고. 직접 작업하지 않음"

# 토큰 압축 설정
hermes -p producer-ii config set compression.threshold_tokens 50000
hermes -p producer-ii config set auxiliary.compression.provider openai-codex
hermes -p producer-ii config set auxiliary.compression.model gpt-6-luna

# ~/.hermes/profiles/producer-ii/.env
# Discord 봇도 별도로 생성해 새 BOT TOKEN과 해당 사용자의 Discord 숫자 ID를 넣는다 (기존 producer의 채널과 겹치지 않게 전용 채널 ID만 입력)
DISCORD_ALLOWED_CHANNELS=<새 채널 ID>
DISCORD_HOME_CHANNEL=<새 채널 ID>

# ~/.hermes/profiles/producer-ii/config.yaml
discord:
  require_mention: true
  free_response_channels: "<새 채널 ID>"
  allow_mentions: { everyone: false, roles: false }
  free_response_auto_thread: true    # 지시마다 스레드 생성 (기본값 false)
display:
  memory_notifications: "off"
  platforms:
    discord:
      tool_progress: "off"
      interim_assistant_messages: false  # "작성 중" 같은 중간 메시지 표시 여부
      long_running_notifications: false  # 오래 걸릴 때 알림을 받으려면 true
      busy_ack_detail: false

# 칸반 도구 및 터미널 시작 폴더 설정 (kanban.dispatch_profiles는 워커 팀원 8개 고정이므로 수정하지 않는다)
hermes -p producer-ii tools enable kanban
hermes -p producer-ii tools enable kanban --platform discord
hermes -p producer-ii config set terminal.cwd "$HOME/Workspace"

# ./astraon update로 SOUL, 스킬, 도구, 자동 재개 예약 적용 및 게이트웨이 재시작
cd ~/astraon-hermes && git pull && ./astraon update
```

## 관리 명령

패키지 폴더(`~/astraon-hermes`, 저장소 `harpuria/astraon-hermes`)에서 `./astraon <명령>`. 평소에는 `update` 하나만 쓴다. 각 명령 뒤에 `--help`.

| 명령 | 언제 |
| --- | --- |
| `update` | 새 패키지를 받을 때마다(`git pull` 뒤). SOUL·스킬 적용 + 도구 정리 + 자동 재개 예약 + 게이트웨이 재시작(돌고 있는 카드가 있으면 먼저 묻는다). 끝나면 Discord에서 `/new` |
| `setup` | 새 Mac에서 처음 한 번 |
| `check` | 뭔가 이상할 때. 결과는 `_studio/env-check/`에 |
| `templates` | 게임 템플릿 3개를 최신으로 (fast-forward만, Playwright 브라우저도 맞춤) |
| `cards` | 카드 보기·보관 (`archive`가 기본으로 보드 전체, 확인 후) |
| `clean` | 디스크가 찰 때. 다시 만들 수 있는 빌드·검증 산출물만 지운다 (`--deep`은 `node_modules` 등까지) |
| `backup` | 주 1회나 큰 변경 전. Hermes 환경(프로필·설정·키)을 zip으로, 게이트웨이를 잠시 멈추고 `_studio/backup/`에 최근 5개 보관 |
| `browsers` | Playwright 브라우저만 다시 설치할 때 (`setup`·`templates`가 자동으로 실행) |
| `recover` | 멈춘 작업 자동 재개 예약 확인(`status`), 즉시 실행(`run`), 켜고 끄기(`on` / `off`). `update`가 자동으로 켬 |
| `tools` | 봇 도구만 다시 맞출 때 (`update`가 같이 함. `--skills`를 붙이면 Hermes 기본 스킬도 정리해 프롬프트 토큰 절약) |
| `git` | 프로젝트 저장소 초기화·이전 구조 병합 (`setup` / `migrate`, 보통은 Producer가 알아서 실행) |

설정 파일(`.env`, `config.yaml`)의 기존 값은 보존하고, 바꾸기 전 파일은 `~/.hermes/astraon-backups/`에 남는다. Finder로 `profiles` 폴더를 덮어쓰지 않는다.

## 프로젝트와 Git

```
~/Workspace/
├─ _studio/            공통: game-templates/, env-check/, tools/, backup/, logs/, state/
└─ <프로젝트>/          예: sky-hop (영문 소문자·숫자·하이픈)
   ├─ 00_project.md, 06_decisions.md, 05_playtest.md, 07_retrospective.md   Producer 기록
   ├─ 00_inbox/        CEO가 넘긴 원본
   ├─ 01_research/     조사
   ├─ 02_design/       살아 있는 기획 문서 (각 문서 맨 위 "한눈에"만 읽으면 된다)
   ├─ 04_build/game/   게임 코드, DEVLOG.md
   └─ 05_playlogs/     다른 기기에서 복사해 붙여넣은 플레이 기록 (.jsonl)
```

- 프로젝트 폴더 하나가 **Git 저장소 하나**(브랜치 `dev`, `main`은 PR로만). Producer가 만들 때 `git init`하고, engineer가 기능마다 게임 폴더를 커밋하고 카드 끝에 문서 스냅샷을 남긴다.
- 원격 작업은 CEO가 말할 때만 Producer가 한다: "저장소 만들어줘", `"저장소 연결해줘 <주소>"`, "푸시해줘", "PR 올려줘", "머지해줘". 강제 푸시·pull·rebase는 하지 않는다. Mac에서 `gh auth login`이 되어 있어야 한다.
- 다른 PC에서는 `git clone -b dev <주소>` 한 번으로 문서와 코드를 받는다. Kanban 보드와 봇 기억은 옮겨지지 않는다.

50MB 넘는 파일은 커밋에서 자동으로 빠지고 Producer가 `.gitignore`에 넣을지 Git LFS로 올릴지 묻는다. "상태?"에 안 올린 커밋 수가 나오고, 7일이 지나거나 20개가 넘으면 "푸시해줘"를 권한다. `./astraon check`에도 프로젝트별 저장소 상태가 나온다.

## 꼭 알아둘 것

- **보고**: Producer는 결재·꼭 필요한 질문·풀 수 없는 막힘·플레이 가능·완료만 보낸다. 10줄 이내, 결론 먼저. 카드 완료·막힘은 Hermes가 `✔`·`⏸`로 따로 알린다.
- **막힘**: 팀원은 도구·키·입력이 없을 때만 멈추고, 나머지는 부분 완료로 넘긴다. CEO에게 올라오는 막힘은 돈·계정·설치·디자인 원칙 충돌뿐이다. 사용량 한도·네트워크로 막힌 카드는 풀리면 자동으로 다시 시작하고, 하루 넘게 안 풀리면 한 번 알린다.
- **플레이 가능**: 빌드마다 실행 방법, 이번에 확인할 것, 스크린샷이 온다. 웹 빌드는 Mac에서 `tools/play_web.command`를 열고(처음 실행 시 macOS 보안·로컬 네트워크 허용), 같은 Wi-Fi의 휴대폰에서 창에 뜬 주소로 연다. 스크린샷·파일이 Discord에 안 올라오고 로그에 `'NoneType' object has no attribute 'File'`이 보이면 Hermes 첨부 버그다: `find ~/.hermes ~/.local /Applications -name adapter_media.py 2>/dev/null`로 찾은 파일 상단에 `import discord` 한 줄을 넣고 게이트웨이를 재시작한다(`hermes update` 뒤 다시 적용).
- **에셋**: 앵커를 고르면 스타일이 잠긴다. 이미지는 래스터만(SVG·코드 그림 금지), 카드당 생성 20회. 단순 색 변형(`recolor`)과 기본 대기 동작(`breathe`)은 이미지를 새로 뽑지 않고 코드·팔레트 치환으로 처리하며, 시각 검수(`vision_analyze`)도 같은 그룹 2\~4장을 한 장으로 묶어 호출 수를 아낀다.
- **사운드**: 효과음은 자동으로 만들어져 들어가고, 음악·음성은 프롬프트를 받아 직접 만든 뒤 `02_design/audio/inbox/`에 넣거나(다른 기기면 Discord에 파일 첨부 + `"사운드 <id>"`) "사운드 넣었어"라고 보낸다. 빌드는 소리를 기다리지 않는다.
- **비용·사용량 절약**: 코딩 모델은 engineer 본체 모델과 분리되며, 작은 수정(`규모: 작음`)·문구·사운드·에셋 동기화 중 코드 변경이 없는 카드는 CLI 호출과 중복 `[검증]` 카드를 생략한다(5번째 빌드마다 전체 검증). `tech-qa`도 직접 `tools/verify`를 실행해 Codex·Claude Code 구독 한도를 쓰지 않고, 중간 체인·통과 검증 알림은 Producer가 대형 스킬 로드 없이 즉시 넘긴다. 동시 실행 4개, 봇당 1개, 세션 중 모델 변경 금지(프롬프트 캐시 유지). 구독 로그인 공유(Codex·Claude Code 코딩, `art-director` Codex 이미지 생성, 압축 보조 모델)는 해당 구독 한도를 함께 쓰고, 9개 프로필 메인 모델 API와 ElevenLabs 효과음은 각 요금제·호출 기준으로 과금된다.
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
- 프로젝트: Discord에서 "푸시해줘" (게임에 반영된 가공 에셋은 커밋되며, 용량이 큰 마젠타 원본 `02_design/assets/game/raw/`와 `05_playlogs/*.jsonl`은 Git에서 제외된다).
- 새 Mac: macOS 사용자 계정 이름을 같게 맞추면 절대경로 수정이 필요 없다. `hermes import <백업.zip>` → 저장소 clone, Node·Godot 설치 → 계정 이름이 다르면 `terminal.cwd`·`kanban.default_workdir` 수정 → 기존 Mac 게이트웨이를 멈춘 뒤 `hermes gateway install`·`start`.
- `~/.hermes`는 iCloud 같은 동기화 폴더에 두지 않는다.
