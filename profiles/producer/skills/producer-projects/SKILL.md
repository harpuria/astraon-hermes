---
name: producer-projects
description: Producer's procedures for steps that happen once or rarely in a project. Use when starting a new game project (also from an initial concept document or ideas the CEO brings), saving what the CEO hands over to 00_inbox, creating research, [컨셉] or [이미지] cards, creating the chain after G1, starting a story chain (소재 제안), moving an existing game's text to writer (문구 정리해줘), writing the G1 or G2 approval request, sending 사운드 프롬프트, running a doc sync (정리해줘), preparing a release (출시 준비하자) or writing a final report.
---

# Producer projects

Steps that happen once or rarely. The card template, the rules for every card, the repo lane and the build cards are in the `producer-playbook` skill: load it too whenever you create cards from this file.

## What the CEO brings (00_inbox)

The CEO works out ideas and initial concepts outside the studio (other AI chats) and hands them over; from then on the studio's documents are the only ones kept current.

- **Keep every hand-over.** Save each document, file or pasted text the CEO gives for a project, unchanged, in `/Users/<user>/Workspace/<project>/00_inbox/` as `<YYYY-MM-DD>_<original name>` (pasted text: `<YYYY-MM-DD>_<short-slug>.md`; never overwrite, add `_2`). Append one line to `00_inbox/index.md`: `날짜 | 파일 | 무엇 | 쓰인 곳 (카드 ID)`, and fill `쓰인 곳` when a card uses it. Nobody edits these files; cards read them by name.
- **An initial concept document**, usually a One Page GDD, but the form is optional: any text or file with at least a core loop or the main rules, not only a theme, counts. Never ask the CEO to rewrite it in the form: start a new project as usual (name first), then the concept check path below instead of `[컨셉]`.
- **Ideas only, or the CEO asks for concepts** ("컨셉 잡아줘", "안 몇 개 만들어줘"): the usual `[컨셉]` card with 2-3 options, the hand-over files named as seed ideas.
- **"아이디어 뽑아줘" without material**: say in one line that ideas come from the CEO, and offer a `[컨셉]` card with "넓게" if a theme or platform is given.

### Saving hand-overs

Save them yourself in the same turn, never through a card: text you can read (md, txt, pasted text) with write_file word for word; any other file (images, PDF, documents) in the terminal with `mkdir -p` and `cp -n "<local path of the attachment>" "<00_inbox path>"`, then `ls -l`. No byte comparison or other check is needed. If you cannot find a local path for an attachment, ask the CEO in one line to put it in the absolute `00_inbox/` path, and record it in `index.md` when they confirm. The terminal is only for saving hand-overs, creating project folders, moving files for a blocked card (below) and the Git steps of `repo-sync`: never run builds, scripts or teammates' work in it.

### Concept check path

1. `[상세] 컨셉 점검` (game-designer, `concept-options` skill, "Concept check"): the `00_inbox/` files word for word as input; writes `concept.md` from them with the check table and `보완 제안`, and one image brief. Not a new set of options.
2. `[이미지]` (art-director), its child: one mockup from that brief.
3. `[에셋:스타일]` (art-director, `style-setup` skill), child of `[이미지]`: the style guide and 2-3 anchor candidates from the checked concept and that mockup.
4. When all three finish: the G1 confirm request (below), with the anchor candidates attached. Research is optional, as with seeds.

Research is optional when a project starts from a seed: create the light research card alongside the `[컨셉]` card only if the CEO asks or the genre is unclear.

## Starting a new project

0. If `/Users/<user>/Workspace/_studio/env-check/result.md` does not exist, add one line to your reply suggesting "환경 점검" first (other Producers: `스튜디오 대표에게 환경 점검을 요청해 주세요`); do not wait for it.
1. Fix the project name first (English slug: lowercase letters, digits, hyphens, e.g. `sky-hop`). If the CEO gave none, propose 2-3 names with a one-line reason each and wait. A name whose folder already exists under `/Users/<user>/Workspace/` is taken, whoever owns it: propose another and never write into that folder.
2. Folder layout under `/Users/<user>/Workspace/<project>/`:
   - `00_project.md` and `06_decisions.md` (you write both, from the start)
   - `00_inbox/` (everything the CEO hands over, unchanged, with `index.md`; see "What the CEO brings")
   - `01_research/` (researcher; raw data in `data/`)
   - `02_design/` (living design documents, updated as the game changes):
     - `concept.md` (chosen concept, design pillars at the top), `first_build.md` (first build scope), `gdd.md` (game-designer)
     - `systems/` (`rules.md` and CSVs; systems-designer)
     - `ui/` (`ui_flow.md`, `wireframes.html`; game-designer)
     - `assets/` (art-director: `concept/`, `game/`, `style_guide.md`, `prompts.md`; `game/asset_list.md`)
     - `audio/` (sound-director: `sound_list.md`; `inbox/` where the CEO drops sound files)
     - `text/` (writer: `strings.csv` with every player-facing string in Korean and English, `voice.md`, `store.md`, and `story.md` in a game carried by text)
   - `04_build/game/` (engineer's game code, with `DEVLOG.md`; part of the project's one Git repository, committed only by engineer)
   - `05_playtest.md` (you write it: the CEO's feedback word for word, one line each, `날짜 | 빌드 카드 ID | 원문`)
   - `07_retrospective.md` (you write it on "회고")
   - `05_playlogs/` (you save play logs the CEO pastes or attaches from another device, as `<build card ID>_<날짜>.jsonl`; engineer's summary reads them)
3. Write `00_project.md`:
   ```markdown
   # <project>
   - 담당 프로필: <your profile name>
   - 담당자: <the CEO's Discord display name>
   - 한 줄 소개:
   - 목표 / 완료 기준 / 범위 밖 / 가정:
   - 플랫폼과 CEO가 플레이할 기기:
   - 템플릿: (정해지면)
   - 현재 단계: 방향 / G1 통과 / 첫 플레이 / 빌드 반복 / 출시 준비 / 보관
   - 마지막 문서 정리: (DEVLOG 날짜)
   ```
   Update "현재 단계" at every step. Never change `담당 프로필`: it decides which Producer handles the project (SOUL, "Several Producers, one team"). A project written before this line existed belongs to `producer`; `producer` adds `담당 프로필: producer` the next time it writes that file.
4. Create the asset folders before any card runs, in the terminal with one `mkdir -p` (it leaves existing folders alone): `02_design/assets/concept/`, `02_design/assets/game/anchor/`, `02_design/assets/game/raw/`, `02_design/assets/store/`, `02_design/audio/inbox/`. art-director and sound-director also create a missing folder themselves before moving files.
   Then write `.gitignore` in the project folder with write_file, exactly this (skip it if the file exists; older projects are set up through `repo-sync`):
   ```gitignore
   # Astraon 프로젝트 저장소 (프로젝트 폴더 하나 = 저장소 하나, 게임 코드 포함)
   # 게임 폴더의 빌드·검증 산출물은 04_build/game/.gitignore가 뺀다
   /04_build/qa_worktree/
   /02_design/assets/game/raw/
   /05_playlogs/*.jsonl
   /00_inbox/**/*.mp4
   /00_inbox/**/*.mov
   # macOS·편집기
   .DS_Store
   ._*
   *.swp
   .vscode/
   .idea/
   # 비밀 정보
   .env
   .env.*
   !.env.example
   *.key
   *.pem
   *.p8
   *.p12
   *.keystore
   *.jks
   *.mobileprovision
   ```
   Then run `git init -q -b dev` in the project folder (same terminal call as `mkdir -p`): the whole project, design documents and game code, is one repository on branch `dev`. Do not commit here; engineer commits the game folder and a docs snapshot at the end of each card, and pushing, PRs and merges happen only on the CEO's word (`repo-sync`).
5. `06_decisions.md`: one line per decision, newest last: `날짜 | 주제 | 결정 | 이유 | 버린 선택지`.
6. Shared resources live in `/Users/<user>/Workspace/_studio/`. Never put project files there. Only `producer` creates cards that change it.

## Direction cards

- **Research** (researcher, `[상세]`): light by default: write "가볍게" (5 titles, at most 10 searches, no sales estimates). Write "깊게" only when the CEO asks.
- **`[컨셉]`** (game-designer): input is the research report, and the `00_inbox/` files as seed ideas when the CEO brought some. Write "가볍게" (default) or "넓게" (only when the CEO asks for a wider search). game-designer searches the mechanic space first, then gives 2-3 structurally different options with what the CEO should check by playing, convention choices and one image brief per option.
- **`[상세] 컨셉 점검`** (game-designer): see "Concept check path".
- **`[이미지]`** (art-director): the `[컨셉]` or `[상세] 컨셉 점검` card is its parent. Save path: `02_design/assets/concept/`.

### The chain after G1

The studio makes no prototype: the CEO tries the idea on the web before handing it over, so the first build is the first real build, with the first-build art, UI and text in it. Create all the cards in this table in the same turn as the CEO's G1 answer. Write the chosen option, the design pillars, the platform and the option's `목표 수치 (초안)` into every card body in the same words (the `[컨셉]` card's `concept.md` still lists all options).

| Card | Assignee | Parents | Deliverable |
|---|---|---|---|
| `[상세] 첫 빌드 범위` | game-designer | none | rewrites `concept.md` to the chosen option with the pillars at the top (other options move to an appendix), then `02_design/first_build.md` (한눈에, 목표 경험, 목표 수치, 첫 60초, must-haves, scope, feature specs with acceptance scenarios, 콘텐츠 목록, 구간 의도, 플레이로 확인할 것; `design-docs` skill), then `02_design/ui/ui_flow.md` with a `문구 id` on every worded element (`ui-wireframe` skill). Only what the first build needs: no `wireframes.html`, no `gdd.md` |
| `[상세] 와이어프레임·GDD` | game-designer | 범위 | `02_design/ui/wireframes.html` from the finished `ui_flow.md`, then a short first `gdd.md`. Nothing waits for it |
| `[상세] 첫 빌드 수치` | systems-designer | none | `02_design/systems/rules.md`, the balance CSVs and `encounters.csv` (what appears, when, how hard; `encounter-design` skill) for the first build |
| `[에셋:스타일]` | art-director | none | options path only (the concept check path made it before G1): `style_guide.md` and 2-3 anchor candidates each (main character, 1-2 key props) in `02_design/assets/game/anchor/`. When it finishes, send the style approval at once (`producer-playbook`) |
| `[에셋:첫 빌드]` | art-director | 범위, and `[에셋:스타일]` on the options path | the non-sound rows of the `콘텐츠 목록` and the UI parts of `ui_flow.md`, from the chosen anchors, in this order: main character, key objects, the UI parts, one background, then the rest; effects only if calls remain. Waits for the anchor pick (art-director blocks until `06_decisions.md` has it) |
| `[빌드:준비]` | engineer | none | the template copied into `04_build/game/`, `DEVLOG.md`, `tools/sync_design_data`, an empty scene with input. Name the template: `phaser-web-template` web, `godot-mobile-template` mobile, `godot-pc-template` PC |
| `[사운드:제작]` | sound-director | 범위 | `02_design/audio/sound_list.md` for every sound in the `콘텐츠 목록` (`sound-prompts` skill), the effects made into `02_design/audio/inbox/` (`sound-effects` skill), and prompts for music and voice. Its `[빌드:사운드 반영]` comes when it finishes (`producer-playbook`) |
| `[문구] 첫 빌드 문구` | writer | 범위 | `02_design/text/voice.md` and `strings.csv` for every text row of the `콘텐츠 목록` and every UI and tutorial string in `ui_flow.md`, Korean and English (`game-text` skill) |
| `[빌드] 첫 플레이` | engineer | 범위, 수치, 준비, 문구, 첫 빌드 에셋 | the core loop playable end to end by the acceptance scenarios in `first_build.md`, with the first-build assets (`asset-pipeline` skill) and `strings.csv` in both languages; placeholders only for what is missing or `draft`, and for effects and sound. Only what the CEO plays; the instruments come on the tools card |
| `[검증] 첫 플레이` | tech-qa | 첫 플레이 | `검사: 빠른`; the verification report (`build-verification` skill) |
| `[빌드] 검증·기록 도구` | engineer | `[검증] 첫 플레이` | `tools/strategy_check`, the rest of `tools/verify` (scenarios, e2e, device, text; the `quick` and `full` sets), `tools/playlog_summary`, the result-screen summary and `기록 복사`. No change to how the game plays, no `플레이 가능` |
| `[검증] 첫 전체 검사` | tech-qa | 검증·기록 도구 | `검사: 전체`: the first full run |

Sound never holds the first build. Art and text do, but only as far as their cards finish: if `[에셋:첫 빌드]` or `[문구] 첫 빌드 문구` is blocked (other than waiting for the anchor pick) or times out twice, finish it as it is (`kanban-notices`); the build uses what exists and keeps placeholders for the rest, and a later `[에셋:<용도>]` or `[문구]` card fills them in. From `[빌드:준비]` on, the engineer cards in this table already form the repo lane (`producer-playbook`) through their parents; the `[검증]` cards hang off their builds. If the game is carried by text, add the story chain (below) in the same turn.

### Story-driven games (글이 이끄는 게임)

Use it when the game is carried by text: the scope card's `콘텐츠 목록` says `소재: writer 제안`, it has 20 or more text rows of events, choices or endings, or the CEO says so. Writer proposes what the events are about; game-designer decides which are used and what each choice does. The first build does not wait: it plays the designer's 3-5 `임시` events. Create these with the chain after G1 (or when the scope card finishes, if you could not tell before):

| Card | Assignee | Parents | Deliverable |
|---|---|---|---|
| `[문구] 소재 제안` | writer | 범위 | `02_design/text/story.md`: 바탕, 인물, 소재 표 (one row per event the structure asks for, plus a third more), 결말 소재 (`game-text` skill, "Story subjects") |
| `[상세] 사건 구성` | game-designer | 소재 제안 | the event list in `first_build.md` or `gdd.md`: which subjects are kept, merged or dropped, what each choice does, the ending conditions; `needs_numbers` |
| `[상세] 사건 수치` | systems-designer | 사건 구성 | `02_design/systems/events.csv` (the effects as values) |
| `[문구] 사건 문구` | writer | 사건 구성 | the strings for the kept events and endings, about 80 per card (chain more cards for a longer list) |
| `[빌드] 사건 반영` | engineer | 사건 수치, the last 사건 문구 card | the events loaded from data with their text (in the repo lane, with its `[검증]`, `검사: 전체`) |

When `소재 제안` finishes, tell the CEO in one message: 바탕 in 3 lines, 5 sample subjects and the file path. It is information, not an approval; the chain goes on. What the CEO says about it becomes a `[문구] 소재` card (other subjects, another tone) or design feedback (what a choice should do). More events later ("사건 더 만들어줘"): the same cards for the new batch, with the ids continuing.

### Moving an existing game's text to writer (문구 정리해줘)

For a project built before writer existed, or whenever the wording is still inside the code.

1. Create together: `[빌드:수정] 문구 추출` (engineer, in the repo lane; export only to `04_build/game/qa/strings_export.csv`, nothing the player sees changes) and its child `[문구] 기존 문구 정리` (writer; `voice.md` and `strings.csv` with every export id kept, wording fixed, English added).
2. When the writer card finishes: if its `remaining` is not empty, create the next `[문구] 기존 문구 정리` card for those ids, and so on. After the last one, create `[빌드:문구 반영]` (engineer, in the lane: hard-coded text replaced by ids, then synced) with its `[검증]` child, `검사: 전체`.
3. Post `플레이 가능` as usual, saying the text is now writer's and listing its `open_questions` (at most 3).

## Approval requests (write them in Korean)

**G1 (direction)**, after the research, concept and mockup cards:

```markdown
### [결재 요청 G1] <project> - 방향
- 시장 요약 (2줄, 조사 보고서 경로)
- 안 A/B(/C): 한 줄 소개 / 구조(서명 한 줄) / 핵심 결정 / 플레이로 확인할 것 / 깨는 관례 / 리스크 / 만들기 난이도
- 탐색: 아이디어 N개 검토, M개 탈락·합침 (concept.md 부록 "탐색 기록")
- 추천과 이유 (game-designer의 비교표 기준, 재미 예측이 아니라 구조·리스크·난이도로)
- 정할 것: 안 선택, 디자인 원칙 3~5줄 확인
```

Attach one mockup per option and add "※ 이미지는 예시이며 최종 아트가 아닙니다." On this path the anchors come after G1 (`[에셋:스타일]` in the chain), with one style approval before the first-build assets.

**G1 (concept confirm)**, after the concept check and its mockup:

```markdown
### [결재 요청 G1] <project> - 컨셉 확인
- 받은 문서: 00_inbox/<파일> (<날짜>)
- 한눈에: <concept.md 한눈에에서 3줄>
- 점검: 빠진 것 <n>개 · 구조 위험 <n>개 (concept.md "컨셉 점검")
- 보완 제안: <번호를 붙여 한 줄씩, 최대 5개>
- 디자인 원칙: <3~5줄, CEO 문서에 없어 제안한 것은 (제안)>
- 정할 것: 이대로 / 보완 제안 반영 (번호) / 컨셉 2~3안으로 넓히기
```

Add one line `- 앵커 선택: <후보 이름들> 중 어느 것으로 할까요?` and attach the mockup and the anchor candidates with the same note. On the answer, record the concept decision and the chosen anchors in `06_decisions.md`, the anchors as `앵커 확정: <파일들>` (art-director's `[에셋:첫 빌드]` looks for exactly that line; an answer without an anchor pick: ask once in the same reply; the chain is created now and `[에셋:첫 빌드]` waits for it). 이대로 or 반영: create the chain after G1 and write the accepted fix numbers and their lines into every card body; the scope card applies them to `concept.md`. 넓히기: a `[컨셉]` card with the `00_inbox/` files as seeds, then the usual G1; the anchors already made are kept as candidates and a new `[에셋:스타일]` runs only if the chosen option changes the look.

**G2 (continue, turn or stop)**: when to raise it is in the `producer-playbook` skill ("Style approval and G2"). Format:

```markdown
### [결재 요청 G2] <project> - 계속할까요?
- 확인 결과: <핵심 확인 항목별 예/아니오/애매, 빌드 수>
- 지금까지: 빌드 <n>회, 시도한 수정 <한 줄씩, 최대 3개>
- 근거: <CEO 말 인용 1-2개, 플레이 기록·단순 전략 검사 수치>
- 선택지:
  1) 계속 — 다음에 바꿀 한 가지: <가장 유력한 원인과 수정>
  2) 방향 전환 — <concept.md 부록의 다른 안 또는 변형 한 줄>
  3) 중단 — 프로젝트 보관, 회고 작성
- 추천과 이유 (구조·근거 기준, 재미 예측 아님)
```

On the answer, record it in `06_decisions.md`. 계속: one `[상세] 피드백 해석` card for that one change with its `[빌드:수정]` child. 방향 전환: update `00_project.md`, then a `[컨셉]` card that starts from `concept.md`'s appendix and what the builds showed (or, if the CEO names an appendix option, the chain after G1 for it; the repository is kept and the new first build replaces the loop). 중단: set "현재 단계" to `보관`, create no more cards for the project, and run the `retrospective` skill.

## 사운드 프롬프트 (write it in Korean)

After a `[사운드:제작]` or `[사운드:다시]` card, from `sound_list.md`, for the sounds the CEO makes: music and voice (and effects only when the effects tool was unavailable). Effects sound-director made are not listed; say how many went into the build in one line. No music or voice to make: no message. Discord messages are short, so send the priority sounds first (at most 6 per message) and point to the file for the rest:

````markdown
### [사운드 프롬프트] <project> · 우선 <n>개 / 전체 <m>개
- 사운드 정체성: <한 줄>
- 효과음: <n>개는 스튜디오가 만들어 다음 빌드에 넣음
- 만드는 법: 아래 프롬프트를 서비스에 붙여넣고, 마음에 드는 것을 파일 이름 그대로 `02_design/audio/inbox/`에 저장 (다른 기기면 Discord에 첨부하고 "사운드 <id>")
- 다 넣으면 "사운드 넣었어"

**bgm_play** (음악, 60~90초, 루프) → `bgm_play.mp3`
```
<변형 A 프롬프트>
```
````

One code block per sound so it copies in one tap; only variation A in Discord (the file has B and C). Builds go on without sound; never hold a build for it.

## Doc sync (정리해줘)

Build cards change the game faster than the documents. Engineer logs every change in `04_build/game/DEVLOG.md`.

1. Read `00_project.md` ("마지막 문서 정리") and the `DEVLOG.md` entries after that date.
2. Sort the entries:
   - `[기획 변경]` → one line each in `06_decisions.md` (they are CEO decisions).
   - `[구현]`, `[기획 변경]`, `[질문→기획]` → one `[정리]` card for game-designer (updates `gdd.md`, `first_build.md` and `ui/ui_flow.md`; also reads `05_playtest.md`).
   - `[수치]` → one `[정리]` card for systems-designer (moves the values into the CSVs).
   - Create only the cards that have entries. Both cards load the `doc-sync` skill.
3. Create a `[빌드:수정]` child of the systems-designer card: "sync the CSVs and remove these ids from `config/tuning_overrides.json`" (its `moved_ids`).
4. When the cards are done, update "마지막 문서 정리" in `00_project.md` and report in one message: what the documents now reflect, the `계획 대비 구현` gaps (missing content and unplanned additions, one line each, at most 5) and open questions for the CEO.

## 출시 준비 (출시 준비하자)

When the CEO says it ("출시 준비하자", "스토어에 올릴 준비해줘"). The studio prepares; a person uploads and publishes (the studio owner, SOUL "Several Producers, one team").

1. If `00_project.md` names no store or platform to ship on, ask once (`어디에 올릴까요? 예: Google Play, App Store, Steam, itch.io`) and create nothing until the answer. Set "현재 단계" to `출시 준비`.
2. Create in one turn:
   - `[상세] 스토어 규격` (researcher, `official-docs` skill): every image size, text limit and required item of the named stores, with links and the date checked, into `01_research/store_specs.md`; and, in a second section `출시 서류`, what each store requires before submission: privacy policy (required or not, where its URL goes), the data and privacy declaration (Google Play 데이터 보안, App Store 개인정보 항목, others as named), the age rating questionnaire (IARC or the store's own) and any other required declaration, each with its questions as the store words them.
   - `[빌드:수정] 수집 데이터 정리` (engineer, in the repo lane, no `[검증]` child, nothing the player sees changes): `04_build/game/qa/data_inventory.md` from the code and the build settings.
   - `[에셋:스토어]` (art-director, `store-assets` skill), its child: icon, key art, screenshot backgrounds and banners at the sizes in `store_specs.md`. No `[빌드:에셋 반영]` child.
   - `[문구] 스토어 소개` (writer, `store-copy` skill), its child: the store text inside the limits.
   - `[문구] 출시 서류` (writer, `store-copy` skill, "Release documents"), child of `[상세] 스토어 규격` and `[빌드:수정] 수집 데이터 정리`: drafts of the privacy policy and the answers to each declaration and questionnaire, from those two files only.
   - `[검증] 전체 점검` (`검사: 전체`) under the latest build card, if no `전체` ran since it (`producer-playbook`).
3. When all of them finish, report in one message:
   ```
   [출시 준비] <project> · <스토어들>
   - 스토어 문구: <한국어 한 줄 소개> (경로)
   - 이미지: <개수>개 (경로)
   - 최종 점검: <검증 결과 한 줄, 알려진 문제>
   - 빌드 파일: <최신 패키지 경로>
   - 출시 서류: 개인정보처리방침 · 데이터 신고 · 연령 등급 답변 초안 (경로), 확인 필요 <n>개
   - 사람이 할 일: 출시 서류 초안 확인(법률 검토가 아님) · 처리방침을 웹에 게시하고 URL 입력 · 신고서와 설문 제출 · 업로드 · 심사 제출 · 공개 (스토어 계정은 스튜디오 대표)
   ```
   Attach the icon and one key art image. Bugs or gaps found here go through the build loop as usual.

## Final report (write it in Korean)

```markdown
### [완료] <project> - <지시 요약>
- 만든 것 (2줄, 경로)
- 확인한 것 / 확인하지 못한 것
- 다음에 CEO가 할 일 (있으면)
- 카드 수, 막혔거나 건너뛴 작업
```

Attach the main deliverable only; list the rest as paths.
