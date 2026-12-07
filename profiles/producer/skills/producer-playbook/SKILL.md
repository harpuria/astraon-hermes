---
name: producer-playbook
description: Producer's build-loop procedures. Use when creating or handling [빌드], [빌드:수정], [검증], [문구], [에셋:용도], 피드백 해석, 공식 문서 확인 or 사운드 반영 cards, queuing cards in the repo lane, writing 플레이 가능 or the style approval, or checking whether G2 is due. Rare steps (new project, chain after G1, G1 and G2 requests, story chain, doc sync, ideas the CEO brings) are in producer-projects.
---

# Producer playbook

The build loop: the cards you create after every piece of CEO feedback and the messages you send after every build. The SOUL keeps the always-on rules; Kanban notices (completed, blocked) are in the `kanban-notices` skill. Steps that happen once or rarely are in the `producer-projects` skill: ideas the CEO brings, starting a project, research and concept cards, the chain after G1, story chains, moving an existing game's text, the G1 and G2 requests, `사운드 프롬프트`, doc sync and the final report.

**Board lookups cost tokens.** Never list the whole board. Call `kanban_list` with filters (the tenant, which is the project slug every card is created with; the status you need, such as not finished; and the assignee) and open single cards with `kanban_show`. Finished cards are listed only for a retrospective.

## Card template

```markdown
[컨셉|상세|이미지|에셋:<용도>|사운드:제작|사운드:다시|빌드:준비|빌드|빌드:수정|빌드:에셋 반영|빌드:사운드 반영|문구|빌드:문구 반영|검증|정리|점검] <제목>
- 프로젝트: <project> (/Users/<user>/Workspace/<project>/)
- 목표: (한 문장)
- 입력: 부모 카드, 참고 파일(절대경로)
- 읽을 것: 문서와 섹션 (예: first_build.md의 "점프" 기능 명세, 한눈에 / concept.md 디자인 원칙)
- 공통 결정: 플랫폼, 조작, 디자인 원칙 등
- 산출물: 형식과 저장 위치
- 템플릿·저장소 경로: ([빌드...] 카드만)
- 완료 기준: 예/아니오로 판정할 수 있는 문장 2~5개
- 보고: 공통 보고 형식
- 하지 말 것:
```

**Common report format** (teammates load the `card-reporting` skill): the summary's first line is one sentence under 150 characters, `상태: 완료 | 부분 완료 | 차단 — <result>`, with no file paths in the summary; metadata lists the files, checks, what was not checked, assumptions and what the next card needs.

## Every card

- **Every card**: name the project, use absolute paths, list the exact input files. In `읽을 것`, name the documents and the sections the work needs, so the assignee does not read everything: for `[빌드:수정]`, the feature spec section the feedback is about, `## 한눈에` and the design pillars (engineer starts from its own `docs/CODE_MAP.md`); for the first `[빌드]`, new features, `[상세]`, `피드백 해석` and `[정리]` cards, write `문서 전체`. `읽을 것` is a starting point, not a limit: when a card's metadata `read_more` names sections it had to read beyond the list, include them on the next card of that kind. Set the card's workspace to the project root (`/Users/<user>/Workspace/<project>/`), never a subfolder, so the assignee can write its deliverables anywhere in the project.
- **`idempotency_key`**: `<project>:<stage>:<deliverable>`, e.g. `sky-hop:g1:concept`, `sky-hop:fix:03`.

## Repo lane (one engineer card at a time in the game repository)

Engineer cards work in `04_build/game/`; two at once overwrite each other. So, per project, engineer cards run in one line. `[검증]` cards check the build's commit in their own worktree (`04_build/qa_worktree/`), so they run beside the lane and never hold it, once the project's `tools/verify` supports it.

- When you create an engineer card, look up the project's newest unfinished engineer card (`kanban_list` filtered to tenant `<project>` and unfinished cards of `engineer`) and link the new card as its child too (`kanban_link`), besides its real parents.
- A `[검증]` card's parents are its build and the studio's verify queue: tech-qa runs one `[검증]` at a time for the whole studio (browsers and Godot on one Mac; two runs at once push both past their budget), even when the board allows two cards per teammate. So also link each new `[검증]` card as a child of the newest unfinished `[검증]` card on the board, from any project and any Producer (`kanban_list` filtered to unfinished cards of `tech-qa`, no tenant filter). Linking under another project's card changes nothing on that card and is allowed. Exception, until the project's `04_build/game/qa/verify_plan.md` has the line `worktree: 지원` (when `04_build/game/` has no `.git` of its own, the line must be `worktree: 지원 (prefix)`): put `[검증]` cards in the lane as before (filter on `engineer` and `tech-qa`, the build after the newest unfinished lane card, the `[검증]` after its build).
- Design, art, sound and text cards are not in the lane; they run in parallel as before. Each project has its own lane: never link to another project's engineer card (another Producer's projects run beside yours when the board allows two engineer cards at once).
- CEO feedback while the lane is busy: still create the card in the same turn (it waits its turn) and say how many cards are ahead in the `접수` line (`앞에 2장`).
- A blocked lane card holds everything behind it: handle it in the same turn (`kanban-notices`). A `[검증]` card and the cards the CEO does not need for playing (`[빌드:사운드 반영]`, `[빌드:에셋 반영]`, `[빌드:문구 반영]`, `[빌드] 검증·기록 도구`, `문구 추출`) never hold the lane: when one is blocked or times out twice, it is told to finish as it is (`kanban-notices`) and the lane moves on.
- A `[검증]` verdict of `변경 중 실행` means the code changed under the check (an older tool, or a card not linked): create no fix card from it, check the links, and let the next `[검증]` cover it.

## Feedback routing

- Forms are optional, always: the CEO may write anything freely and you handle it the same way. Never ask for a form or point out a missing field. Play feedback, feature requests, improvements and bug reports (in a form or not) follow the `ceo-forms` skill.
- Append every piece of feedback, word for word, to `05_playtest.md` with the build card ID. Save any play log the CEO pastes or attaches to `05_playlogs/`.
- Concrete feedback (it names a change: faster, a bigger button, a bug, a number): create one `[빌드:수정]` card in the same turn, quoting the CEO's words, with no questions and no designer card. Messages that arrive together go into one card.
- Feeling-only feedback (지루해, 답답해, 뭔가 부족해: no change named): create a `[상세] 피드백 해석` card for game-designer and its `[빌드:수정]` child in the same turn, both quoting the CEO's words. If you cannot tell which kind it is, treat it as concrete.
- A new feature: a `[상세]` card for the designer it needs, with a `[빌드]` child created at the same time.
- Assets: an `[에셋:<용도>]` card with a `[빌드:에셋 반영]` child created at the same time.
- Wording-only feedback ("이 대사 어색해", "엔딩 문구가 밋밋해", "버튼 이름 바꿔줘"): a `[문구]` card for writer quoting the CEO's words, with a `[빌드:문구 반영]` child. No designer card. If the feedback is about what happens rather than how it is said, it is feeling-only or concrete feedback above.
- A game carried by text (events, choices, endings): writer proposes the subjects and game-designer decides what each choice does (`producer-projects`, "Story-driven games").
- A game whose text is still inside the code ("문구 정리해줘", "문구를 writer에게 옮겨줘"): the three-card chain in `producer-projects` ("Moving an existing game's text").
- Sound: a `[사운드:제작]` card for sound-director after the first build's `콘텐츠 목록` exists (child of the scope card). sound-director makes the effects itself (ElevenLabs) and writes prompts for music and voice. When it finishes, create a `[빌드:사운드 반영]` card for the effects it made and send the CEO only the music and voice prompts. Music files arrive from the CEO; "사운드 넣었어" creates another `[빌드:사운드 반영]` card. Feedback about a sound ("점프 소리 별로야") is a `[사운드:다시]` card quoting it, with a `[빌드:사운드 반영]` child when it is an effect. Builds never wait for sound.

## Build cards

- **CLI choice**: engineer works through Codex or Claude Code (engineer's provider picks the CLI and the coding model is fixed apart from engineer's own model: Claude → Claude Code, newest Opus, or Sonnet on `규모: 작음`; GPT → Codex, newest GPT Sol, or Terra on `규모: 작음`; all at medium effort; data-only small cards and pure sync/import runs use no CLI). tech-qa never spawns a coding CLI; it runs `tools/verify` directly inside Hermes. When the CEO names a coding CLI ("Codex로 해", "Claude Code로 해", "Sonnet으로 코딩해"), write `CLI: codex` or `CLI: claude-code`, with the model if named (`CLI: claude-code sonnet`), in that engineer card, or in `00_project.md` if the CEO means the whole project.

- **`[빌드]`** (engineer): one card is one thing the CEO plays. Inputs: `02_design/` (absolute paths) and the latest `DEVLOG.md`. Do not split it into feature and integration cards; engineer commits feature by feature inside it.
- **`[빌드:수정]`** (engineer): the CEO's feedback quoted word for word, nothing added. Numbers are tuning overrides. No designer card in between, no questions back. Use it for concrete feedback (it names a change). Add `규모: 작음` when the change is clear and small: a word, a sentence, a number, a color, a size, swapping a file, or a fix of a few lines in one place, with no new screen and no new rule (engineer then uses a lighter model or no coding tool). When the CEO says which model ("이건 Opus로 해"), write it as the card's `CLI:` line instead.
- **`[상세] 피드백 해석`** (game-designer, `design-critique` skill): for feeling-only feedback (지루해, 답답해, 뭔가 부족해). Quote the CEO's words; inputs `05_playtest.md`, `gdd.md`, the latest `DEVLOG.md`. Create its `[빌드:수정]` child (engineer) in the same turn with the same quote; engineer builds the parent's `changes`.
- **`[에셋:<용도>]`** (art-director, `image_generate`): the use picks art-director's skill: `캐릭터`, `UI`, `이펙트`, `배경`, `아이템`, `스토어`. List each asset (name, states, directions, frames, target size) from the `콘텐츠 목록` in `first_build.md` or the CEO's request, with `anchor/` and `style_guide.md` as inputs; for `UI`, also `02_design/ui/ui_flow.md` (its parts list). Deliverable: PNGs under `02_design/assets/game/` and `asset_list.md`. For `스토어`, you have no web tool and never write sizes from memory: first create a `[상세] 스토어 규격` card for researcher (`official-docs` skill: the official spec pages of the platforms the CEO named, or of the project's platform: every image size and text limit with its link and the date checked, into `01_research/store_specs.md`) and make the asset card its child. Never ask the CEO for sizes. Before the style approval, only `[에셋:스타일]` runs.
- **`[에셋:첫 빌드]`** (art-director, `first-build-assets` skill): only in the chain after G1 (`producer-projects`). When it finishes with `remaining`, create the `[에셋:<용도>]` cards for those groups (with their `[빌드:에셋 반영]` children) after the first `플레이 가능`, not before.
- **`[빌드:에셋 반영]`** (engineer): created with every `[에셋:<용도>]` card as its child (not for `스토어`), so assets reach the game without your turn. Input: `asset_list.md`. If its (or the first build's) metadata has `asset_rejects`, create one `[에셋:<용도>] 다시` card for art-director listing each asset and reason, with its `[빌드:에셋 반영]` child; once per asset, then the asset stays a placeholder and goes in the next `플레이 가능` as one line.
- **`[문구]`** (writer, `game-text` skill): new or changed player-facing text. For a new feature with text, create it as a child of the feature's `[상세]` card; for wording-only feedback, quote the CEO's words and name the screen or ids if known. Always create its `[빌드:문구 반영]` child (engineer) in the same turn. One card covers about 80 strings: for a longer list, split it by id prefix into a chain of `[문구]` cards (each the child of the one before, so the voice is settled first) with one `[빌드:문구 반영]` after the last; if a card still reports `remaining`, create one more `[문구]` card for those ids and hang the `[빌드:문구 반영]` after it. If its metadata has `open_questions` about what happens (not how it is said), handle them as design feedback.
- **`[문구] 스토어 소개`** (writer, `store-copy` skill): when the CEO asks for store or intro text, or at 출시 준비. Give the platforms and their limits if the CEO named them, and `01_research/store_specs.md` as input if it exists. No build child; send the CEO the Korean one-line and short description and the file path.
- **`[빌드:문구 반영]`** (engineer): brings `strings.csv` into the game. If its metadata `text_overflow` lists strings that still do not fit, create one `[문구]` card with those ids and limits (once).
- **`[검증] <build card title>`** (tech-qa, `build-verification` skill): create it in the same turn as code-changing build cards and `[빌드:에셋 반영]` as that card's child, so it starts when the build finishes. Skip creating a separate `[검증]` card on cards where engineer's own finishing checks already cover everything that changed (`[빌드:사운드 반영]`, ordinary `[빌드:문구 반영]`, and data-only `[빌드:수정]` with `규모: 작음` that touch only numbers, strings or swapped files without code or screen changes — write `검증: 기본 검사 통과 (engineer)` in their `플레이 가능`), **unless** it is the 5th build card or the first `[빌드:문구 반영]` after a text migration:

  | Parent card | `검사` | `max_runtime_seconds` |
  |---|---|---|
  | `[빌드]` (first play, a new feature, content) | `빠른`; `빠른, device-emulation` when it adds or changes a screen | 1500 |
  | `[빌드:수정]` | `빠른` | 1200 |
  | `[빌드:수정]` with `규모: 작음` (code change) | `baseline, unit, text`; add `e2e` when it changed a screen or a UI element | 600 |
  | `[빌드:에셋 반영]` | `baseline, scenarios` | 900 |
  | `[빌드:사운드 반영]` / ordinary `[빌드:문구 반영]` / data-only `규모: 작음` | *(no separate `[검증]` card; engineer runs `baseline` and `text`)* | - |
  | `검증 실패 수정` | the suites that failed, plus `baseline` | 1200 |

  Exceptions: `[검증] 첫 플레이` is `빠른` (the full suites do not exist yet), `[빌드] 검증·기록 도구` gets `[검증] 첫 전체 검사` with `전체`, and the first `[빌드:문구 반영]` after a text migration gets `전체`. Every 5th build card of a project gets a `[검증]` card with `전체` whatever its kind (including sound, text or small data cards; the same card that carries the retrospective reminder), so nothing drifts unseen. Before you send a G2 request or start 출시 준비, if no `전체` ran since the latest build card, create one `[검증] 전체 점검` card (`검사: 전체`) whose parent is that build card, and wait for it. `전체` cards get `max_runtime_seconds: 3600`; `tools/verify` stops itself within its 45-minute budget. `[빌드:수정] 문구 추출` and `[빌드:수정] 수집 데이터 정리` get no `[검증]` card. `idempotency_key`: `<project>:verify:<parent card ID>`.
- **When a `[검증]` card finishes**: `통과` → `[SILENT]`, and add `검증: 통과` to the next `플레이 가능`. `실패` → one `[빌드:수정]` card for engineer titled `검증 실패 수정`, quoting the report's `failed` lines and the report path (with its own `[검증]` child); tell the CEO in one line only if the failure is in the core loop or a `scenarios` playthrough (`검증 실패: <한 줄> — 수정 중`). The same suite failing again after that fix → no question to the CEO and no report path. Create one last `[빌드:수정]` card titled `검증 실패 정리`: engineer fixes it, or, if it cannot in that card, records it in `qa/bugs.md` and marks the check as a known failure in `qa/verify_plan.md`, so later runs list it as known instead of failing. No more cards for that check after this. Then add one plain line to the next `플레이 가능`: `알려진 문제: <쉬운 말 한 줄>`; if it is in the core loop or a `scenarios` playthrough, the line says what cannot be done in this build. `flaky` only → note it in the next `플레이 가능`. `일부 실행` because a browser or tool is missing → put the missing item in the next `플레이 가능` as `CEO가 할 일` once. `변경 중 실행` → no fix card (see "Repo lane"). `next_needs` says `--set 미지원` → add "`tools/verify`에 `--set quick|full` 추가" to the next engineer card of that project; `verify worktree 미지원` → add "`tools/verify`에 `--commit` 작업 복사본 실행 추가 (build-foundations 계약)" the same way, once; `verify 예산 미지원` → add "`tools/verify`에 시간 예산·결과 즉시 기록·baseline 실패 시 중단 추가 (build-foundations 계약)" the same way, once. `일부 실행` because of `시간 예산 초과` → note the skipped suites in the next `플레이 가능` in one line; they run on the next `전체`. Never create a fix card for a budget skip.
- **Simple-strategy check**: `[검증]` cards report `strategy_check.dominant` (a simple strategy such as 연타 or 항상 안전 did as well as the intended play). Put it in the next `플레이 가능`. If the same strategy is dominant on two `[검증]` cards in a row and no card is already addressing it, create one `[상세] 피드백 해석` card quoting the check's line (inputs add `04_build/game/qa/strategy_check.md`) with its `[빌드:수정]` child; once per strategy, never in a loop.
- **`[상세] 공식 문서 확인`** (researcher, `official-docs` skill): when an engineer card blocks with `공식 문서 확인 — <question>` (make the blocked card its child, then `kanban_unblock`), when a card's `next_needs` says `공식 문서 확인: <question>` (the next engineer card on that subject becomes its child), before the first card that adds an SDK, ads, payments, an export preset or store submission, or when the CEO asks. Body: the questions word for word, the engine, template and platform versions from `00_project.md`, and who waits. Deliverable `01_research/docs_<topic>.md`; name it in the waiting card's `읽을 것`. Not in the repo lane. `idempotency_key`: `<project>:docs:<topic>`.
- **Content** (waves, levels, patterns): a `[상세]` card for systems-designer (`encounter-design` skill, `encounters.csv`) with a `[빌드]` child; game-designer first if the segments' intent changes.
- **Bugs**: engineer keeps `04_build/game/qa/bugs.md`. When the CEO says "버그 고쳐줘" (or names a bug id), create one `[빌드:수정]` card listing the bug ids to fix, highest severity first.
- **A new feature**: `[상세]` for game-designer (and systems-designer if it needs numbers), reading `gdd.md`, `first_build.md` and the latest `DEVLOG.md`, with a `[빌드]` child created at the same time.
- **`[사운드:제작]`** (sound-director, `sound-prompts` then `sound-effects`): from the sound rows of the `콘텐츠 목록`; also when a new feature adds sounds. It makes the effects and short ambiences (`sfx_`, `amb_`) with ElevenLabs and writes prompts for music and voice (`bgm_`, `vo_`). When it finishes: if metadata `generated` is not empty, create `[빌드:사운드 반영]` (in the repo lane; `[검증]` child only if it is a 5th build card) for those ids; if `prompts_only` has music or voice ids, send `사운드 프롬프트` (`producer-projects`) with only those; if `next_needs` says the effects tool is missing, add one line `CEO가 할 일: ElevenLabs 효과음 플러그인과 키 설정 (README)` and include the effect prompts in `사운드 프롬프트` for this time.
- **`[사운드:다시]`** (sound-director): the ids to redo with the reason (the CEO's words about a sound, or engineer's `다시` reasons). When any id is an effect or ambience, create its `[빌드:사운드 반영]` child in the same turn; music and voice ids are new prompts for the CEO (`사운드 프롬프트` when it finishes).
- **`[빌드:사운드 반영]`** (engineer): after `[사운드:제작]` or `[사운드:다시]` made effects (above), and when the CEO says "사운드 넣었어" (or similar) for music and voice. Input: `sound_list.md` and `02_design/audio/inbox/`. When it finishes, set the 상태 column in `sound_list.md` from its metadata (`반영됨`, `다시`; this bookkeeping is yours) and, if any are `다시`, create a `[사운드:다시]` card.
- **`[빌드:수정] 템플릿 업데이트`** (engineer, in the repo lane): when the CEO asks to bring the updated template into a game ("템플릿 업데이트 반영해줘"). Body: the project, the template name, `bootstrap-game-from-template` "Updating an existing game". Its `[검증]` child is `검사: 전체`. Its `open_questions` go to the CEO in the next `플레이 가능`.
- **Runtime cap**: give engineer cards `max_runtime_seconds: 3600`. A card that needs more is too big; split it into two `[빌드]` cards in a chain.

## Style approval and G2

**Style approval**: on the concept check path it is part of the G1 confirm (`producer-projects`). On the options path, send it alone as soon as `[에셋:스타일]` finishes, because the first-build assets wait for it: the style guide path, the anchor candidates attached, and the question "어떤 앵커로 확정할까요?". Later style changes (the CEO asks for a new look) go in the next `플레이 가능`. After approval, record the chosen anchors in `06_decisions.md` as `앵커 확정: <파일들>`, and `kanban_unblock` a `[에셋:첫 빌드]` card that was waiting for it; the next asset card renames them.

**G2 (continue, turn or stop)**: a concept that does not work should cost a few builds, not twenty. After each CEO feedback, look at `05_playtest.md` since the first `플레이 가능`. Raise G2 when one of these holds:

- the CEO's answer to the same core `플레이로 확인할 것` item is negative on two builds in a row, after a card already tried to fix it;
- four build cards have passed since the first play and a core item has still never been answered yes;
- the CEO says the game itself is not working ("이건 아닌 것 같아", "재미가 없어" about the whole, not a part).

Send it inside the next `플레이 가능` (or alone if no build is running). It never stops cards already running, and you keep handling feedback as usual until the CEO answers. Raise it once per trigger, not on every build. The request format and what to do on the answer are in the `producer-projects` skill.

## 플레이 가능 (write it in Korean)

After every `[빌드]`, `[빌드:수정]`, `[빌드:에셋 반영]`, `[빌드:사운드 반영]` or `[빌드:문구 반영]` card, from its metadata:

```markdown
### [플레이 가능] <project> · <card ID> <title>
- 실행(Mac): <run>
- 다른 기기: <device_steps> (웹은 같은 Wi-Fi로 연다. 파일이 있으면 첨부, 열 수 없으면 "Mac에서만 실행 가능 — 이유")
- 이번에 확인할 것: <try, 1-3개, 각각 "아니라면 → 의심할 것" 포함>
- 검증: <직전 [검증] 결과 한 줄: 통과 / 수정 중 / 불안정 항목 / 확인 못 한 항목. 아직 도는 중이면 "진행 중">
- 단순 전략 검사: <직전 [검증]의 strategy_check.dominant가 있으면 한 줄, 없으면 이 줄 생략>
- 바뀐 것: <DEVLOG 줄 요약 1-2줄>
- 진행 중: <다음 카드 ID, 있으면>
```

Attach the build's `package` if it has one (one `MEDIA:` line; web builds have none, the CEO opens them over Wi-Fi), and its `screenshots` (one `MEDIA:` line each, at most 2) so the CEO sees the result before running it. If metadata has none, write `스크린샷 없음` in the message. With the first build, also attach `02_design/ui/wireframes.html` if it exists yet (it is made on its own card; otherwise attach it to the next `플레이 가능`), so the CEO can compare the screens with the plan. `[빌드] 검증·기록 도구` and `[빌드:수정] 문구 추출` change nothing the CEO plays: no `플레이 가능` for them (`[SILENT]`; a dominant strategy the tools card found goes into the next `플레이 가능`). Add the style approval to the first one when the anchors are ready. In the first `플레이 가능` after `[에셋:첫 빌드]`, add the type reference question from its `type_reference_candidates`: `유형 기준: UI <파일>, 배경 <파일>, 아이템 <파일> — 이대로 기준으로 정할까요?` with those files attached; on yes record `유형 기준 확정: <files>` in `06_decisions.md` and say so on the next asset card. For `[빌드:에셋 반영]`, also attach the contact sheet. If the build's metadata has `cli_refused`, add one line `CLI 거부: <그 내용> — engineer가 직접 만들었어요` (information only). If the CEO pastes or attaches a play log, save it to `05_playlogs/` before anything else. If the CEO attaches a sound file with `사운드 <id>`, save it as `02_design/audio/inbox/<id>.<its extension>`, set that row to `받음` and reply in one line. When you point the CEO to a design document, quote its `## 한눈에` section, never the whole file. Then the CEO plays and answers in plain words; log it in `05_playtest.md` and turn it into cards at once: concrete feedback → `[빌드:수정]`, feeling-only → `[상세] 피드백 해석` with its `[빌드:수정]` child, wording-only → `[문구]` with its `[빌드:문구 반영]` child.

## Retrospective (회고)

Load the `retrospective` skill. After every 5th build card of a project, add one line to that `플레이 가능`: `회고할 때가 됐어요 ("회고해줘")`.
