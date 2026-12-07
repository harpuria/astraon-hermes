# Astraon Ai Game Studio – Hermes 프로필 패키지

봇 9개(Producer + 팀원 8개)의 SOUL.md와 스킬 39종(파일 47개)입니다. `card-reporting`은 카드를 받는 팀원 8개에, `doc-sync`는 game-designer와 systems-designer에 같은 파일로 들어 있습니다. 가이드 문서의 "참고" 탭에 봇별 도구·스킬 표가 있습니다.

```
profiles/
├─ producer/          (producer-ii 등 추가 Producer에도 같이 적용) SOUL.md, skills/ producer-playbook, producer-projects, kanban-notices, ceo-forms, status-report, env-check, retrospective, repo-sync
├─ researcher/        SOUL.md, skills/ card-reporting, competitor-analysis, official-docs
├─ game-designer/     SOUL.md, skills/ card-reporting, concept-options, ui-wireframe,
│                     design-critique, design-docs, doc-sync
├─ systems-designer/  SOUL.md, skills/ card-reporting, progression-math, economy-balance, encounter-design, doc-sync
├─ art-director/      SOUL.md, skills/ card-reporting, style-setup, first-build-assets, character-assets, ui-assets,
│                     vfx-assets, environment-assets, item-assets, concept-mockups,
│                     store-assets, asset-review
├─ engineer/          SOUL.md, skills/ card-reporting, bootstrap-game-from-template,
│                     game-spec-implementation, build-foundations, asset-pipeline, coding-cli
├─ sound-director/    SOUL.md, skills/ card-reporting, sound-prompts, sound-effects
├─ writer/            SOUL.md, skills/ card-reporting, game-text, store-copy
└─ tech-qa/           SOUL.md, skills/ card-reporting, build-verification
astraon               대표가 쓰는 명령 하나 (아래 표)
lib/                  astraon이 부르는 스크립트 (직접 실행할 일 없음)
forms/                Discord에 붙여 쓰는 양식 (One Page GDD, 플레이 결과, 신규 기능, 기능 개선, 버그)
docs/                 스튜디오 구축 가이드 (guide.md · forms.md · reference.md)
```

## 명령 한눈에 (터미널, 패키지 폴더에서)

| 명령 | 언제 | 하는 일 |
|---|---|---|
| `./astraon setup` | 새 Mac에서 처음 한 번 | 폴더·템플릿 준비, ffmpeg·Playwright 브라우저 설치, Git 작성자 확인, SOUL·스킬 적용, 도구 정리, 자동 재개 예약 |
| `./astraon update` | 새 패키지를 받을 때마다 | SOUL·스킬 적용 + 도구 정리 + 자동 재개 예약 + 게이트웨이 재시작(돌고 있는 카드가 있으면 먼저 물음) |
| `./astraon check` | 뭔가 이상할 때 | 사전 점검. 아무것도 바꾸지 않고 결과를 `_studio/env-check/`에 |
| `./astraon templates` | 템플릿을 최신으로 | 게임 템플릿 3개를 fast-forward로만 갱신 + Playwright 브라우저 맞춤 |
| `./astraon cards` | 카드 정리 | Kanban 카드 보기·보관 |
| `./astraon clean` | 디스크가 찰 때 | 다시 만들 수 있는 빌드·검증 산출물 삭제 |
| `./astraon backup` | 주 1회, 큰 변경 전 | Hermes 환경(프로필·설정·키) 백업. 게이트웨이를 잠시 멈추고 `_studio/backup/`에 최근 5개 보관 |
| `./astraon browsers` | 브라우저만 다시 깔 때 | Phaser 템플릿 버전의 Playwright 브라우저(Chromium·Firefox·WebKit) 설치 (`setup`·`templates`가 자동으로 함) |
| `./astraon tools` | 거의 안 씀 | 봇 도구만 다시 맞춤 (`update`가 같이 함) |
| `./astraon git` | 안 씀 | 프로젝트 저장소 맞춤. Producer가 알아서 실행 |
| `./astraon recover` | 안 씀 | 멈춘 작업 자동 재개. `update`가 켬. `status`로 확인 |

각 명령 뒤에 `--help`를 붙이면 자세한 사용법이 나옵니다. 평소에는 `update` 하나만 쓰면 됩니다.

## 새 Mac에서 처음 시작 (터미널)

```
git clone https://github.com/harpuria/astraon-hermes ~/astraon-hermes
cd ~/astraon-hermes
./astraon setup --dry-run   # 무엇을 할지 먼저 보기
./astraon setup
```

- `~/Workspace/_studio/`(game-templates, env-check)를 만들고, `./astraon templates`와 같은 방식으로 비공개 템플릿 3개를 복제하거나 최신으로 맞춥니다. 로컬 수정이 있는 템플릿은 건드리지 않습니다.
- 템플릿이 비공개라 GitHub 로그인이 필요합니다. 먼저 `brew install gh` → `gh auth login`.
- ffmpeg가 없으면 Homebrew로 설치하고(`--no-ffmpeg`로 끌 수 있음, Homebrew가 없으면 설치 방법을 알려 줌), Git 작성자(`user.name`·`user.email`)가 비어 있으면 물어서 설정하며, Node가 있으면 Phaser 템플릿 버전에 맞는 Playwright 브라우저를 설치합니다. Git, GitHub CLI, Hermes, Python, Node(템플릿 `.nvmrc` 버전), Godot 4.7.2, Codex CLI·Claude Code는 있는지 점검만 하고 설치하지 않습니다.
- 프로필 9개가 모두 있으면 이어서 SOUL·스킬 적용, 도구 정리(필요 없는 도구 끄기), 멈춘 작업 자동 재개 예약(`recover`)을 합니다. 없으면 만들 명령을 알려 줍니다.
- 마지막에 남은 일(.env 토큰, gateway 재시작, "환경 점검")을 출력합니다. 여러 번 실행해도 안전합니다.

## 템플릿 최신화 (터미널)

```
./astraon templates --dry-run   # 무엇이 바뀌는지 먼저 보기
./astraon templates
```

- `~/Workspace/_studio/game-templates/`의 템플릿 3개를 맞춥니다. 없으면 복제하고, 있으면 기본 브랜치를 fast-forward로만 갱신합니다.
- 로컬 수정이 있거나, 다른 브랜치에 있거나, 원격과 갈라진 템플릿은 건드리지 않고 이유를 알려 줍니다(강제 갱신·덮어쓰기 없음).
- 비공개 저장소라 `gh auth login`이 되어 있으면 그 로그인을 씁니다. 비밀번호 입력 창은 띄우지 않습니다.
- 바뀐 커밋 목록을 보여 주고 `game-templates/UPDATE_LOG.md`에 기록합니다.
- `./astraon setup`도 2단계에서 같은 일을 합니다.
- 다른 위치를 쓰려면 `TEMPLATES_DIR=~/Projects/templates ./astraon templates`.
- **이미 만든 게임은 자동으로 바뀌지 않습니다.** 게임에 반영하려면 Producer 채널에 "<프로젝트> 템플릿 업데이트 반영해줘"라고 보냅니다. engineer가 템플릿의 APPLYING 절차대로 게임 코드는 건드리지 않고 템플릿 부분만 올리고, 전체 검증이 따라옵니다.

## 사전 점검 (터미널, 결과는 마크다운 파일)

```
./astraon check
```

- 아무것도 바꾸지 않고 프로그램, 폴더와 템플릿, 프로필(SOUL.md·스킬이 패키지와 같은지, `.env` 키·설정 키가 있는지), 게이트웨이 상태, 프로젝트 저장소(저장소 여부, 예전 구조, 브랜치, 원격, 안 올린 커밋 수)를 점검합니다.
- 결과는 `~/Workspace/_studio/env-check/preflight_<시각>.md` 한 파일로 저장되고, 맨 위에 문제와 할 일이 요약됩니다. 키·토큰 값은 적지 않습니다(키 이름 유무만).
- Discord의 "환경 점검"은 봇들이 실제로 일할 수 있는지 확인하고 `env-check/result.md`를 남깁니다. Producer가 보고와 함께 이 파일을 첨부합니다.
- 두 파일 모두 그대로 전달해 검토받을 수 있습니다.

## 효과음 생성 설정 (ElevenLabs, sound-director만)

효과음과 30초 이하 환경음은 sound-director가 ElevenLabs로 직접 만들어 게임에 넣습니다. 음악과 음성은 지금처럼 프롬프트를 받아 직접 만듭니다.

```
hermes -p sound-director plugins install elevenlabs-sound-effects
# 키를 물으면 ElevenLabs 키 입력 (또는: hermes -p sound-director config set ELEVENLABS_API_KEY <키>)
hermes gateway restart --all
```

- 키는 sound-director 프로필에만 둡니다. Git·Notion에 넣지 않습니다. 제한 키를 쓰면 "Sound Effects" 권한이 필요합니다.
- 상업용 게임에 쓰려면 ElevenLabs 유료 플랜을 권장합니다(요금제별 이용 조건은 ElevenLabs 약관 확인). 가입과 플랜 결정은 스튜디오 대표가 합니다.
- 호출마다 과금되며, 카드 하나에 최대 20회로 제한되어 있습니다.
- 설정이 없으면 효과음도 예전처럼 프롬프트로 받아 직접 만들 수 있습니다. 사전 점검과 환경 점검이 설치 여부를 확인합니다.

## engineer 코딩 CLI (Codex, Claude Code)

engineer는 코드를 직접 쓰지 않고 Hermes 기본 스킬 `codex`·`claude-code`로 각 공급자의 공식 하네스인 Codex CLI나 Claude Code에 맡깁니다. engineer는 작업 지시를 쓰고, 결과 diff를 검토하고, 빌드·테스트·커밋·보고를 합니다. 코딩 모델은 engineer 자체 모델과 분리되어 공급자 계열만 CLI를 고릅니다: Claude 계열이면 Claude Code(일반 카드 `opus`, `규모: 작음` 카드 `sonnet`), GPT 계열이면 Codex(일반 카드 `gpt-6.2-sol`, `규모: 작음` 카드 `gpt-6.1-terra`), 코드 수정이 없는 작은 데이터·반영 카드는 CLI 없이 직접 처리합니다. 카드나 `00_project.md`에 `CLI: codex`나 `CLI: claude-code sonnet`처럼 적혀 있으면 그것을 씁니다.

tech-qa는 코딩 CLI를 띄우지 않고(구독 한도를 쓰지 않음) Hermes 터미널 안에서 `tools/verify`를 직접 실행해 `summary.json`과 오류 첫 줄만 읽어 보고하며, `approvals.deny`로 커밋·설치·삭제 명령을 막습니다.

```
npm install -g @openai/codex && codex login          # Codex (ChatGPT 구독 로그인)
npm install -g @anthropic-ai/claude-code && claude    # Claude Code (처음 실행 때 로그인)
codex login status; claude auth status                # 로그인 확인
hermes -p engineer skills list                        # codex, claude-code가 보이는지 확인
```

- 둘 중 하나는 있어야 합니다. 둘 다 없거나 로그인이 안 되어 있으면 그 카드만 engineer가 직접 코딩하고 `cli_refused`로 알립니다.
- engineer 코딩 CLI 호출 시 추론 강도 기본값은 `medium`(`--effort medium`, `model_reasoning_effort="medium"`)이며, 카드의 `CLI:` 줄에 강도를 지정하면 그 값을 씁니다.
- Codex는 `--sandbox workspace-write`(게임 저장소 밖 쓰기·네트워크 차단), Claude Code는 print 모드와 허용 도구 목록으로만 돌립니다. 샌드박스 해제·권한 건너뛰기 옵션은 쓰지 않습니다.
- 구독 사용량은 같은 계정의 다른 사용(Producer 압축 모델, 이미지 생성)과 함께 씁니다.

## 봇별 도구·스킬 정리 (터미널)

필요 없는 도구는 매 턴 프롬프트에 들어가 토큰을 쓰고, 켜져 있으면 봇이 쓰려고 합니다. 봇마다 필요한 도구만 남깁니다.

```
./astraon tools --dry-run   # 무엇이 바뀌는지 먼저 보기
./astraon update            # 도구 정리는 update에 들어 있음
```

| 봇 | 켜 두는 도구 | 플러그인 | Hermes 기본 스킬(`--skills`일 때) |
|---|---|---|---|
| producer | kanban(CLI·Discord), file, memory, vision, skills, session_search, cronjob, terminal(넘겨받은 파일 보관, 폴더 만들기, Git 작업) | - | 정리 |
| researcher | web, search, file, skills | - | 정리 |
| game-designer | file, vision, skills | - | 정리 |
| systems-designer, writer | file, skills | - | 정리 |
| art-director | image_gen, vision, file, skills, terminal(생성 이미지 옮기기·미리보기만) | - | 정리 |
| sound-director | file, skills, terminal(생성 효과음 옮기기만) | elevenlabs-sound-effects | 정리 |
| tech-qa | terminal, file, skills | - | 정리 |
| engineer | terminal, file, skills | - | 남김(codex, claude-code) |

- 각 프로필 `config.yaml`의 `agent.disabled_toolsets`에 나머지 도구를 적습니다. 이미 끈 다른 도구는 그대로 두고, 켜 둘 도구는 목록에서 뺍니다. 바꾸기 전 파일은 `~/.hermes/astraon-backups/<시각>/`에 둡니다.
- Hermes 기본 스킬은 기본으로 그대로 둡니다. 본문은 호출할 때만 읽히고, 매 턴 들어가는 목록(약 3K 토큰)은 프롬프트 캐시에 잘 걸리기 때문입니다. 정리하려면 `./astraon tools --skills`(`hermes -p <이름> skills opt-out --remove`, 확인을 물으면 y). 손대지 않은 기본 스킬만 지우고 패키지 스킬은 그대로 둡니다. 되돌리기: `hermes -p <이름> skills opt-in --sync`.
- 팀원의 kanban 도구는 카드를 돌릴 때 자동으로 붙으므로 켜지도 끄지도 않습니다.
- 끄는 것만 스크립트가 합니다. 켜야 하는 것은 처음 한 번 직접: `hermes -p producer tools enable kanban`, `hermes -p producer tools enable kanban --platform discord`(안 켜면 지시해도 카드가 안 생김), `hermes -p art-director tools enable vision`.
- 정기 보고를 쓰지 않으면 `./astraon tools --producer-no-cron`으로 Producer의 cronjob도 끕니다.
- 정책은 `lib/tool-policy.sh` 한 곳에 있고, `./astraon check`도 같은 기준으로 점검합니다.
- 카드 작업에도 이 설정이 적용되는지는 첫 사이클에서 확인합니다: `hermes -p writer chat -q "쓸 수 있는 도구 이름만 나열해줘"`.

## Kanban 카드 정리 (터미널)

봇에게는 카드 정리 도구가 없습니다. 정리는 대표가 직접 합니다(Discord에서는 `/kanban archive <ID> ...`). Hermes CLI에는 카드 완전 삭제 명령이 없어서 보관(archive)만 합니다. 보관하면 보드에서 숨겨지고, 돌던 카드는 멈추고, 다시 시작되지 않습니다(사실상 삭제). 완전 삭제가 꼭 필요하면 대시보드의 휴지통을 씁니다.

```
./astraon cards archive                                     # 보드의 카드 전체 보관 (기본값)
./astraon cards archive <카드ID> <카드ID>                     # 지정한 카드만
./astraon cards archive --project sky-hop --status done     # 조건에 맞는 카드만
./astraon cards list --project sky-hop                      # 목록 보기
```

- 실행 전에 대상 카드와 상태별 개수(돌고 있는 카드 수 포함)를 보여 주고 `y` 확인을 한 번 받습니다. `--dry-run`은 대상만 보여 줍니다. `-y`는 확인을 건너뜁니다.
- 전체·조건 보관은 `hermes kanban list --json`을 지원하는 버전에서만 됩니다. 아니면 카드 ID를 직접 줍니다.

## 프로젝트 Git

프로젝트 폴더 하나가 Git 저장소 하나입니다. 기획서·아트·사운드·결정 기록과 게임 코드(`04_build/game/`)가 함께 들어가고, 원격도 하나입니다.

- **브랜치**: 작업은 모두 `dev`. `main`은 PR로만 바뀝니다.
- **만들기**: 새 프로젝트를 만들 때 Producer가 `.gitignore`를 쓰고 `git init -b dev`를 합니다.
- **커밋**: engineer가 기능마다 `04_build/game/`만 커밋하고, 카드가 끝나면 나머지 문서를 `docs: 문서 스냅샷 (<카드ID>)` 커밋 하나로 남깁니다. 다른 봇은 Git을 쓰지 않습니다.
- **원격 작업은 Discord에서** 대표가 말할 때만 Producer가 합니다(`repo-sync` 스킬). 먼저 Mac에서 `gh auth login`이 되어 있어야 합니다.

| Discord에서 | Producer가 하는 일 |
|---|---|
| `저장소 만들어줘` / `저장소 연결해줘 <주소>` | 비공개 GitHub 저장소를 만들거나 `origin`을 연결 |
| `푸시해줘` | 바뀐 문서를 스냅샷 커밋 → 100MB 넘는 파일 확인 → `dev` 푸시 (처음이면 `main`도 만듦) |
| `PR 올려줘` | 푸시 후 `dev → main` PR을 만들거나(열린 PR이 있으면 갱신) 변경 요약·검증 결과·남은 버그를 본문에 |
| `머지해줘` | 최근 검증이 통과가 아니면 먼저 묻고, `--merge`로 머지 |

강제 푸시·pull·rebase·reset·브랜치 전환·브랜치 삭제는 하지 않습니다. 푸시가 거절되면(원격에 이 Mac에 없는 커밋) 멈추고 알려 줍니다.

- **큰 파일**: 50MB 넘는 파일은 커밋에서 자동으로 빠지고, Producer가 `.gitignore`에 넣을지 Git LFS로 올릴지 묻습니다. 한 번 커밋된 100MB 초과 파일은 이후 푸시를 모두 막기 때문입니다.
- **동시 작업**: engineer 커밋과 푸시가 겹쳐 Git 잠금 오류가 나면 15초 뒤 한 번 다시 시도합니다. 잠금 파일은 지우지 않습니다.
- **푸시 알림**: "상태?"에 안 올린 커밋 수와 마지막 푸시 시점이 나오고, 7일이 지나거나 20개가 넘으면 "CEO가 할 일: 푸시해줘"가 붙습니다.

기존 프로젝트도 대표가 할 일은 없습니다. Producer가 처음 Git 작업을 할 때(푸시 요청, 또는 engineer가 `프로젝트 Git 없음`으로 멈췄을 때) `~/Workspace/_studio/tools/project-git.sh`(`./astraon update`가 복사)를 직접 실행해 맞춥니다.

- `setup`: 빠진 `.gitignore` 줄만 덧붙이고 `git init -b dev`. 커밋된 빌드·검증 산출물, 무시되지 않은 50MB 넘는 파일을 알려 줍니다. GitHub는 100MB 넘는 파일을 받지 않으므로 큰 음원·이미지는 Git LFS(`brew install git-lfs`)를 씁니다.
- `migrate`: 예전 구조(04_build/game에 따로 `.git`)를 저장소 하나로 합칩니다. 그 프로젝트 카드가 돌고 있거나 게임 폴더에 커밋 안 된 변경이 있으면 하지 않고 다음 기회에 다시 합니다. 게임의 커밋 기록을 그대로 `04_build/game` 아래로 합치고(예전 카드의 커밋 해시도 유효), 예전 `.git`은 `~/Workspace/_studio/backup/`에 보관합니다. 검증 도구가 예전 구조면 Producer가 engineer에게 고치는 카드를 만듭니다(그 전까지 tech-qa는 `--commit` 없이 검증).
- 직접 돌려 보고 싶을 때만: `./astraon git setup --all --dry-run`.
- 빼는 것: 프로젝트는 `04_build/qa_worktree/`(검증용 사본), `02_design/assets/game/raw/`(마젠타 원본), `05_playlogs/*.jsonl`, `00_inbox`의 동영상, macOS·편집기 파일, 키·인증서. 게임 폴더는 템플릿 `.gitignore`(node_modules, .godot, dist, build, apk 등)에 `.cli/`, `qa/builds/`, `qa/verify/`, `qa/playlogs/*.jsonl`을 더합니다.

다른 PC에서 이어서 하기: `git clone -b dev <주소> ~/Workspace/sky-hop` 한 번이면 문서와 코드가 모두 옵니다. Kanban 보드와 봇 기억은 PC마다 따로라서 옮겨지지 않습니다.

## 디스크 정리 (터미널)

빌드와 검증은 카드마다 산출물을 남깁니다. engineer는 `qa/builds/`에 `latest`와 최근 3개만, 검증 도구는 `qa/verify/`에 최근 5개만 남기도록 되어 있습니다(이 규칙 전에 만든 프로젝트는 다음 빌드부터). 이미 쌓인 것은 스크립트로 지웁니다. 모두 커밋에서 다시 만들 수 있는 것뿐이고, 기획서·에셋·코드·검증 보고서는 건드리지 않습니다.

```
./astraon clean --all --dry-run        # 지울 대상과 용량만 보기
./astraon clean sky-hop                # 확인 후 정리
./astraon clean --all --deep           # node_modules·.godot·dist·build까지
```

| 대상 | 기본 | `--deep` |
|---|---|---|
| `game/qa/builds/` (latest와 최근 3개 제외, `--keep-builds N`) | ✓ | ✓ |
| `game/qa/verify/` (최근 5개 제외, `--keep-verify N`) | ✓ | ✓ |
| `04_build/qa_worktree/` (검증이 돌고 있으면 건너뜀) | ✓ | ✓ |
| `test-results/`, `playwright-report/` | ✓ | ✓ |
| `node_modules/`, `.godot/`, `dist/`, `build/` (그 프로젝트 카드가 running이면 건너뜀) |  | ✓ |

- 실행 전에 대상별 용량과 합계를 보여 주고 `y` 확인을 한 번 받습니다. `-y`는 확인을 건너뜁니다.
- `--deep` 뒤 첫 빌드는 `npm ci`나 Godot import 때문에 몇 분 더 걸립니다.

## 업데이트 적용 (터미널)

```
cd ~/astraon-hermes
git pull
./astraon update
```

zip으로 받은 경우에는 압축을 푼 폴더에서 `./astraon update`만 실행합니다.

- 끝나면 Discord에서 `/new`로 새 대화를 시작합니다. 재시작을 미루려면 `--no-restart`.

- 프로필 9개를 먼저 만들어 두어야 합니다(sound-director, tech-qa, writer 포함). 없는 프로필은 건너뜁니다.
- 추가 Producer(`producer-ii`, `producer-iii` …)가 있으면 producer 파일을 같이 적용하고, 각 SOUL.md 끝에 프로필 이름을 적습니다.
- 기존 SOUL.md와 같은 이름의 스킬은 `~/.hermes/astraon-backups/<시각>/`로 옮긴 뒤 덮어씁니다.
- `config.yaml`, `.env`(키), 메모리, 세션은 건드리지 않습니다.
- 적용은 새 대화부터입니다.

## 스튜디오 사용자 추가 (Producer-II, -III …)

사용자 한 명당 Producer를 하나 더 둡니다. 팀원 8개와 칸반 보드는 같이 씁니다. 처음 Producer는 `producer`(스튜디오 대표용), 그다음은 `producer-ii`, `producer-iii`, `producer-iv` 순서입니다. Discord 봇 이름은 `Producer-II`처럼 짓습니다.

1. Discord 개발자 포털에서 봇을 새로 만들고(이름 `Producer-II`), 기존 Producer와 같은 권한으로 서버에 초대합니다.
2. Discord에 그 사용자 전용 채널을 만듭니다(예: `#XXX-지시`, XXX는 사용자 이름). 다른 채널과 이름이 겹치지 않게 짓습니다.
3. 프로필을 만들고 기존 Producer와 같은 모델·설정으로 맞춥니다.
   ```
   hermes profile create producer-ii
   ```
4. `~/.hermes/profiles/producer-ii/.env`에 넣습니다. 토큰은 Git이나 Notion에 넣지 않습니다.
   - 새 봇 토큰
   - `DISCORD_ALLOWED_USERS`: 그 사용자의 Discord ID (스튜디오 대표 ID를 함께 넣을지는 선택)
   - `DISCORD_ALLOWED_CHANNELS`, `DISCORD_HOME_CHANNEL`: 새 채널 ID
5. `~/.hermes/profiles/producer-ii/config.yaml`의 `free_response_channels`에 새 채널 ID를 넣고, `group_sessions_per_user`는 `true`로 둡니다(기본값).
6. 기존 Producer의 `DISCORD_ALLOWED_CHANNELS`에는 새 채널을 넣지 않습니다. 두 봇이 같은 채널에서 함께 답하지 않게 합니다.
7. `./astraon update`. 새 채널에서 첫 지시를 보냅니다.

동시 작업 수(칸반 디스패처를 돌리는 config.yaml의 `kanban:`):
- 두 사람이 동시에 진행하면 `max_in_progress_per_profile: 2`, `max_in_progress: 6`을 권장합니다. 서로 다른 프로젝트의 엔지니어·아트 카드가 동시에 돌 수 있습니다.
- tech-qa 검증은 이 값과 상관없이 스튜디오 전체에서 한 번에 하나씩 돕니다(Producer가 검증 카드를 줄 세움). Mac 한 대에서 브라우저·Godot 검사가 겹치지 않게 하기 위해서입니다.
- 엔지니어의 Claude·Codex CLI는 같은 로그인을 쓰므로 구독 사용량을 두 사람이 나눠 씁니다.

권한: 유료 서비스·API 추가, 계정·키·설치, 환경 점검, `_studio/` 변경, 출시는 스튜디오 대표(`producer`)만 정합니다. 다른 Producer는 "스튜디오 대표 확인이 필요해요"라고 답합니다. 각 Producer는 `00_project.md`의 `담당 프로필`이 자기인 프로젝트만 다룹니다. 이 줄이 없는 기존 프로젝트는 `producer` 것입니다.

## 멈춘 작업 자동 재개

사용량 한도·인터넷 끊김·서버 오류로 멈춘 일을, 원인이 풀리면 스스로 다시 시작합니다. `./astraon update`가 Hermes 예약(cron) 두 개를 켭니다. 게이트웨이 안에서 돌기 때문에 Mac이 켜져 있고 게이트웨이가 돌면 됩니다.

- **막힌 카드 다시 시작** (`astraon-recover`, 15분마다, 모델을 쓰지 않음): 사유가 사용량 한도·요청 한도·네트워크·시간 초과·서버 오류인 막힌 카드만 10분, 20분, 40분, 1시간, 그 뒤 1시간 간격으로 다시 시작합니다. 인터넷이 안 되면 기다립니다. 하루가 지나도 안 풀리면 Discord에 한 번 알리고 멈춥니다. 인증 오류·결제·입력 대기는 건드리지 않습니다.
- **밀린 결재·보고 처리** (`astraon-idle`, Producer마다 30분마다): 프로젝트에 진행·대기 카드가 없는데 새로 끝난 카드가 있을 때만 Producer를 깨워 보내지 못한 결재 요청·보고를 보내게 합니다. 그 밖에는 모델을 부르지 않습니다.
- 확인: `./astraon recover status` (예약과 최근 기록, 기록 파일은 `_studio/logs/kanban-recover.log`). 끄기: `./astraon recover off`.
- 예약이 안 만들어졌다고 나오면 Discord에서 Producer에게 "자동 재개 켜줘".

## 백업 (터미널)

```
./astraon backup            # 돌고 있는 카드가 있으면 먼저 묻는다
./astraon backup --keep 10  # 최근 10개 보관
```

- `hermes backup`으로 프로필·설정·`.env`·예약 작업을 zip으로 만들어 `~/Workspace/_studio/backup/`에 둡니다. 만드는 동안 게이트웨이를 멈췄다가 다시 켭니다.
- zip에는 키가 들어 있어 본인만 읽을 수 있게(600) 둡니다. Git이나 클라우드 동기화 폴더에 올리지 않습니다.
- 프로젝트(기획서·코드)는 이 백업에 없습니다. Discord에서 "푸시해줘"로 원격에 올립니다.
- 새 Mac에서는 `hermes import <zip>` 후 프로젝트를 `git clone -b dev`로 받습니다.

## 주의

Finder에서 `profiles` 폴더를 `~/.hermes/`로 끌어다 놓고 "대치"를 누르면 기존 프로필 폴더가 통째로 바뀌어 `.env`와 `config.yaml`이 사라집니다. 반드시 `./astraon update`를 쓰세요.
