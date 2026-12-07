---
name: game-spec-implementation
description: Core rules for every build card - what to read (CODE_MAP first), data-driven numbers, the change loop, the bug list, finishing checks, packaging and reporting. Use on every [빌드] and [빌드:수정] card; [빌드] cards also load build-foundations.
---

# Game spec implementation

You build the game in short cards, each ending in something the CEO can play. The design team keeps the documents; the CEO decides through the cards; you make it work and keep a trail so the documents can catch up.

## Roles

- The **design documents** say what the game is meant to be. They are your starting point and your tie-breaker when the card has not said otherwise.
- The **CEO** decides. The CEO's words quoted in a card win over the documents; you log them as `[기획 변경]` in `DEVLOG.md` so the design team updates the documents.
- **You** make it work: correct rules, data-driven numbers, a build that runs, and an honest account of what you checked and what you assumed.

## Where things are

```
/Users/<user>/Workspace/<project>/
├─ 00_project.md, 06_decisions.md   # goal, current stage, decisions (read-only)
├─ 02_design/                        # living design documents (read-only for you)
│  ├─ concept.md                     # design pillars at the top
│  ├─ first_build.md                 # first playable scope: in / out / done criteria
│  ├─ gdd.md                         # the game as designed and as built
│  ├─ systems/rules.md, *.csv        # formulas, tunable values, encounters.csv (waves, levels, patterns)
│  ├─ text/strings.csv, voice.md     # every player-facing string (writer), ko and en; story.md (subjects)
│  └─ assets/game/asset_list.md      # assets ready for the game
└─ 04_build/game/                    # your repository
   ├─ DEVLOG.md                      # one line per change
   ├─ docs/CODE_MAP.md               # where the code is: read it first, update it last
   ├─ data/                          # copies of the CSVs, made by tools/sync_design_data
   └─ config/tuning_overrides.json   # the CEO's quick number changes
```

Never edit anything outside `04_build/game/`. If a document is wrong or missing something, make the simplest choice that fits the pillars and log `[가정]` and `[질문→기획]`.

## Read little, read the right thing

Reading the whole repository and every document on each card is the main waste of a build card.

1. **`docs/CODE_MAP.md` first.** It lists every module with its job, the data flow (data → rules → presentation), the entry points and the commands. Open only the files it points to for this card. If it is missing or clearly out of date, rebuild it from the repository before you start (40 lines at most).
2. **Then what the card lists** under `읽을 것` (documents and sections). On a `[빌드:수정]` card that is usually the feature's spec section, `## 한눈에` and the pillars, not the whole document.
3. **`읽을 것` is a starting point, never a limit.** When the change touches a rule, state or screen the listed sections do not explain, read that section too, and name what you read beyond the card in metadata `read_more`, so the Producer lists it next time. Never guess at a rule you could have read.
4. The first `[빌드]` card and new-feature `[빌드]` cards read the documents in full.
5. **Update `docs/CODE_MAP.md` last**, in the same commit as the change, whenever you add, move, rename or remove a module, a data file, a tool or a command. Keep it a map (one line per module), not documentation.

```markdown
# CODE_MAP (마지막 갱신: <card id>)
## 실행·검사
- 개발 실행: npm run dev:standalone / 검사: npm run check / 빌드: npm run build:standalone
## 흐름
data/*.csv → src/game/data/loader.ts → src/game/rules/* → src/game/scenes/* → src/ui/*
## 모듈
- src/game/rules/scoring.ts — 점수·콤보 계산 (rules.md 3장, 테스트 scoring.test.ts)
- src/game/scenes/PlayScene.ts — 플레이 화면, 입력 → rules 호출
## 도구
- tools/sync_design_data, tools/playlog_summary, tools/strategy_check, tools/screenshot, tools/verify
```

## Numbers live in data

The CEO tunes numbers constantly; hard-coded numbers make every tuning a code change.

- `tools/sync_design_data` copies `02_design/systems/*.csv` into `data/`. Run it at the start of every card. The game loads `data/` and looks values up by `id`.
- `config/tuning_overrides.json` (`{"<id>": <value>}`) sits on top of the CSV values. When a `[빌드:수정]` card changes a number, put it there, not in code, and log `[수치] <id> <old> → <new> (CEO)`.
- A card may list ids that a doc sync moved into the CSVs: run the sync, then remove those keys.
- Validate on load: unknown or missing ids and values outside the CSV's range fail loudly in development builds.
- A value the CSV lacks: add a named placeholder in the loader, log `[가정]` and `[질문→기획]`.
- Formulas from `rules.md` become named functions whose parameters are those data values.

## Text lives in data

Writer owns every word the player reads, in `02_design/text/strings.csv` (`id`, `ko`, `en`, `max_width`, ...). You never write or reword player-facing text.

- `tools/sync_design_data` also turns `strings.csv` into the template's own string format (Phaser: `src/game/strings.ts`, every language at once; Godot: the translation CSV the project registers). Code refers to text by id only.
- **Use the documents' ids.** UI and tutorial text takes the `문구 id` from `02_design/ui/ui_flow.md` (`ui_<screen>_<element>`), and events, choices, endings and lines take the ids in the `콘텐츠 목록` text rows. Writer uses the same ids, so the table drops in without renaming. For a text the documents give no id, name it by the same pattern and list it in `next_needs`.
- A string the code needs but the table lacks: show a visible placeholder (`[id]`), log `[가정]` and `[질문→기획]`, and name the id in `next_needs` so the Producer gives writer a card. Never invent the wording.
- `[빌드:문구 반영]`: run the sync, run `tools/verify <card id>-pre --only text` when `tools/verify` has the `text` suite (checks every id used in code in both languages and `max_width`), look at the screens the changed strings appear on in **both `ko` and `en`** (text cut off, overflowing its box, wrapping badly in variable-width fonts), fix layout only if needed (never the words; if everything fits with no code change, spawn no coding CLI), and list strings that still do not fit in metadata `text_overflow` with the screen and the limit that would fit.
- Keep the `text` suite in `tools/verify` current: missing ids, empty translations, strings over `max_width`, checked against the synced string data inside `04_build/game/`. Width is counted the way writer counts it: Hangul, CJK and full-width characters 2, everything else 1, a `{placeholder}` 6 unless `notes` gives `width:<n>`, `\n` not counted.

### Moving existing text (`[빌드:수정] 문구 추출`)

For a game built before writer existed, whose wording is in code or scattered data. This card changes nothing the player sees.

1. Find every player-facing string (code, scenes, data files, the template's string table).
2. Write `qa/strings_export.csv` (committed): `id, ko, en, where, max_width, notes`. `id`: the key the code already uses, otherwise a new one by the patterns above. `ko`/`en`: the text exactly as it is now (leave `en` empty if there is none). `where`: screen and file. `max_width`: what the layout holds now, by the width rule above, marked `추정` in `notes` when you could not measure it.
3. Report the count by kind and anything you could not export in `not_verified`. Writer turns the export into `strings.csv`; the `[빌드:문구 반영]` card that follows replaces the hard-coded text with ids and syncs.

## Each change

1. Make the change in a small vertical slice: rule → test → wiring → run.
2. Keep the game runnable after every change.
3. Commit, and add one `DEVLOG.md` line (`[구현]`, `[수정]`, `[수치]`, `[기획 변경]`, `[가정]`, `[질문→기획]`, `[에셋]`).
4. Send a heartbeat after each feature.

Acceptance scenarios in `first_build.md` or the feature spec (`시작 조건 → 플레이어 행동 → 기대 결과`) become tests where the engine allows it: rule-level unit tests for the outcome, and the scenario's setup as a debug start state so the CEO can reach it quickly. A scenario you cannot test automatically goes in `not_verified`. Take the build's `try` from the matching `플레이로 확인할 것` lines, keeping each line's `아니라면 의심할 것`.

Phaser template rules (its `AGENTS.md` has the rest): every text the player sees goes into `src/game/strings.ts` in every language at once; E2E tests find elements by id (`tests/e2e/ui.ts`), never by text; when you replace the demo UI (`src/ui/Shell.ts`), keep `src/ui/system.ts` connected (error and ad input blocking, pause and rotate notices). If only some Playwright projects ran (missing Firefox or WebKit), name the projects that ran in `checks` and the rest in `not_verified`.

A `[빌드:수정]` card still keeps the build's feel and structure: a changed or added action answers the player at once (visual change and a sound slot), UI stays on anchors with its values in one place, and rules stay apart from presentation. The full checklists are in the `build-foundations` skill; load it when a card adds a feature, a screen or a new kind of feedback.

Scope: build what the card asks and, on a `[빌드]` card, what `first_build.md` lists for it. Ideas of your own go in `next_needs` as one-line suggestions.

## Bug list

Keep `qa/bugs.md` in the repository (committed): every bug you find and do not fix in the same card, and every bug the CEO reports.

```markdown
| id | 심각도 | 내용 | 재현 방법 | 발견 | 상태 |
|---|---|---|---|---|---|
| bug-003 | 높음 | 일시정지 후 입력이 안 먹음 | 플레이 중 P → 다시 P → 점프 | 빌드 t_1a2b (CEO) | 열림 |
```

- 심각도: `높음` (crash, softlock, progress or save lost, the core loop cannot be played), `보통` (wrong rule or number, broken feedback, a screen that misleads), `낮음` (cosmetic).
- 상태: `열림`, `고침 (<commit>)`, `재현 안 됨`. Never delete a row.
- A `[빌드:수정]` card for a bug: add the row first, fix it, write a regression test for the rule when possible, then mark it `고침`.
- Fix a `높음` bug you cause before reporting the card. metadata adds `"bugs_open": {"높음": n, "보통": n, "낮음": n}`.

## Small cards (`규모: 작음`)

The Producer marks a `[빌드:수정]` card `규모: 작음` when the change is clear, touches a file or two in a few lines, and adds no screen and no rule. On such a card:

- Do not load `build-foundations`; read only the card's `읽을 것` and `docs/CODE_MAP.md`.
- **Data only** (a word or sentence in `strings.csv`/the strings file, a number in `config/tuning_overrides.json` or the CSV data, a swapped asset file): change it yourself without a CLI, run the sync tool if the data needs it, then the fast check.
- **A few lines of code**: one CLI run with the small-card flags (`coding-cli`).
- Finishing: the fast check, the browser smoke only if a screen or UI id changed, one screenshot, the package, DEVLOG, commit. Skip `tools/check_hardcoded` when no code changed.

## Finishing every build card

In this order, before you report:

1. **Play log summary**: run `tools/playlog_summary` if the project has it yet (the `[빌드] 검증·기록 도구` card builds it; also at the start of every `[빌드:수정]` card, to see what the last build's play showed). metadata `"playlog": "<absolute path of qa/playlogs/summary.md, or null>"`.
2. **Quick checks only**: the template's fast check (Phaser `npm run check`; Godot headless import and the default `tests/integration.tscn` run) and the unit tests for what you changed. **When the card changed a screen, a scene flow or UI ids, the browser smoke on Chromium must pass too before you report** (you run it in the terminal after the CLI ends, `coding-cli`); a test that breaks because the game changed as the card asked is fixed in the same card, never left for `[검증]`. metadata `"e2e_pre": "pass | fail — <first error> | 해당 없음"`. Never run the full E2E across browsers, device emulation, every Godot mode, `tools/strategy_check` or repeated runs in a build card: the `[검증]` child card runs them through `tools/verify` on a cheaper model, with the suites the Producer picks for the kind of card. Waiting on long suites is the most expensive part of a build card.
   - **Keep `tools/verify` current**: when you add a test, a scenario playthrough or a check, add it as a suite (the `build-foundations` skill has the contract) and to `qa/verify_plan.md`. metadata `"verify_added": ["<suite> — <what it covers>"]`.
3. **Hard-coded numbers**: run `tools/check_hardcoded` (warns only). Move each flagged gameplay number into the CSV data or an override, or keep it and give the reason in metadata `hardcoded` (layout pixels, array sizes, math constants).
4. **Screenshots**: 1-2 PNGs of the screen the card changed, saved as `qa/evidence/<card id>_<n>.png` (commit them) with `tools/screenshot`; they go in metadata `screenshots`. If no screenshot is possible, write `스크린샷 없음 — <reason>` in the summary's second line and report `부분 완료` unless the card changed nothing visible.
5. **Package** (below).
6. **`docs/CODE_MAP.md`** updated if the structure changed.
7. **Clean tree**: nothing uncommitted in the game folder (`git status --porcelain -- .` in `04_build/game/` is empty). Then, if anything else in the project changed, one docs snapshot commit from the project folder (it records the design team's files; you change none of them):
   ```bash
   cd /Users/<user>/Workspace/<project>
   git add -A -- . ':(exclude)04_build/game'
   git diff --cached --name-only -z --diff-filter=AM -- . ':(exclude)04_build/game' | while IFS= read -r -d '' f; do
     [ "$(stat -f%z "$f" 2>/dev/null || echo 0)" -gt 52428800 ] && git reset -q -- "$f" && echo "large: $f"
   done
   git diff --cached --quiet -- . ':(exclude)04_build/game' || git commit -q -m "docs: 문서 스냅샷 (<card id>)" -- . ':(exclude)04_build/game'
   ```
   Files over 50MB stay out of Git (GitHub refuses files over 100MB, and a committed one blocks every later push): list each `large:` line in metadata `large_files` and in the summary's second line; the Producer asks the CEO what to do. metadata `commit` is HEAD after it. If the project folder is not a Git repository (an old project with its own repository in `04_build/game/`), skip the snapshot and work as before.

## Package for the CEO's device

The CEO often plays on another device (a phone, a tablet, another computer). Every build card ends with a package for the device named in `00_project.md` ("플랫폼과 CEO가 플레이할 기기"):

- **Web**: the CEO opens web builds over the home Wi-Fi from the Mac, never as files (`file://` blocks the game's scripts and assets). Run `npm run build:standalone` (plain `npm run build` stops without a target; `build:crazygames` is only for a release the CEO approved), copy the output folder (`dist/` unless the template says otherwise) to `qa/builds/<card id>/` and replace `qa/builds/latest/` with it (`rsync -a --delete`). Check it over HTTP: start `python3 -m http.server 4181 --bind 127.0.0.1 --directory qa/builds/latest` in the background, open it with Playwright, look for console errors, then stop the server. Never leave a server running and never bind it to the network yourself. `package`: null. `run` and `device_steps`: "Mac에서 `tools/play_web.command` 더블클릭 → 휴대폰은 같은 Wi-Fi에서 창에 뜬 주소 열기 → 끝나면 Ctrl+C". If `tools/play_web.command` is missing (a project bootstrapped earlier), create it from the `bootstrap-game-from-template` skill.
- **Godot**: export with the preset that matches the device (for example an Android debug export) when the template has one and the export templates are installed; put the file in `qa/builds/`. Never add signing keys. If no preset or export templates exist, write `Mac에서만 실행 가능 — <reason>`.
- Do not commit `qa/builds/` (add it to `.gitignore`); screenshots in `qa/evidence/` are committed.
- Keep the disk small: after packaging, delete everything in `qa/builds/` except `latest/` and the 3 newest card folders or files (`ls -1t`), so old builds do not pile up. Any older build can be rebuilt from its commit.

## Verify what you can, say what you cannot

- Automated: unit tests for every formula and rule, using values from `data/`; a headless or smoke run of the core loop where the engine allows it.
- Build check: it builds and starts without errors in the log.
- Human-only: feel, timing, difficulty, readability, fun. Never claim them; list what the CEO should try.
- Never report as checked what you did not run. Desktop or headless runs do not verify phones, consoles, stores or signing.
- The full suite is tech-qa's: report the quick checks you ran in `checks`, and leave the rest to the `[검증]` card without listing it under `not_verified`.
- **A `[빌드:수정]` card that quotes a `[검증]` failure**: read the report it names (`qa/verify_<card id>.md` and the logs it points to), decide whether the game or the test is wrong, fix that, and rerun only the failing suite with `tools/verify <card id> --only <suite>` to confirm.
- A report whose verdict is `변경 중 실행` is not a failure of the game: do not fix from it.

## Every card's report

From `DEVLOG.md` and `first_build.md`: what is playable now, the `run` command, what the CEO should try, what is left of the first build, and new `[질문→기획]` items.

## DEVLOG

One line per change under today's date, committed with the change. Tags: `[구현]` `[수정]` `[수치]` `[기획 변경]` `[가정]` `[질문→기획]` `[에셋]`.

```markdown
## 2026-11-02
- [구현] 시작 → 플레이 → 결과 화면 흐름 (a1b2c3d)
- [수정] 일시정지 후 입력이 안 먹는 버그 (d4e5f6a)
- [수치] player_speed 4 → 5 (CEO)
- [기획 변경] 목숨 3개 → 1개 (CEO 결정, gdd 4장)
- [가정] 결과 화면에서 바로 재시작 (기획 없음)
- [질문→기획] 실패 후 다시 시작하는 위치는?
- [에셋] 적 3종 반영, draft 1개는 임시 그래픽
```

## Build metadata

On every build card, metadata adds:

```json
{
  "run": "exact command or URL to play this build on the Mac",
  "package": "absolute path of the exported build for the CEO's device, or null (web builds: null)",
  "device_steps": "how to open the package on that device, in 1-3 short steps",
  "try": ["what the CEO should check while playing"],
  "devlog": ["the DEVLOG lines this card added"],
  "commit": "the HEAD commit hash when you finished",
  "screenshots": ["absolute paths in qa/evidence/"],
  "hardcoded": ["numbers check_hardcoded flagged that you kept, each with the reason"],
  "playlog": "absolute path of qa/playlogs/summary.md, or null",
  "verify_added": ["suites you added or changed in tools/verify"],
  "read_more": ["document sections or code you had to read beyond the card's 읽을 것"]
}
```

## Verify failures (`검증 실패 정리`)

The card comes after two fixes already failed: fix it if you can in this card; otherwise add it to `qa/bugs.md`, mark the check as a known failure in `qa/verify_plan.md` (suite, check, bug id, date) and make `tools/verify` report listed checks as `known` instead of `fail`. Never mark a check known on any other card.

## Data inventory (`[빌드:수정] 수집 데이터 정리`)

Change no code; write only `qa/data_inventory.md` and commit it. From the code, the dependencies, the export presets and the template's services, list as they are, never guessed: every SDK and service with its exact version (ads, payments, analytics, crash reporting, login, cloud save), what each one collects or sends and where (identifiers, device data, purchase history, play data, crash logs), every network call the game itself makes, every OS permission requested, what is stored on the device, and whether anything is off in this build (Mock services count as not sending). End with a table `항목 | 수집함 | 무엇을 | 어디로 | 근거(파일·설정)`. Unsure: write `확인 필요` with the reason.

## Engine mapping

| Concept | Godot | Web / HTML5 (Phaser) |
|---|---|---|
| CSV data at runtime | `res://data/`, parsed at load | bundled JSON/CSV in `src/game/data/` |
| Tuning overrides | `res://config/tuning_overrides.json` (dev) | `config/tuning_overrides.json` (dev) |
| Rules layer | plain GDScript classes, no Node | plain TypeScript modules, no Phaser objects |
| Headless run | `--headless` + the template's test scene | the template's `npm run check` and unit tests |

If the engine behaves differently, trust its documentation and log a `[가정]`.
