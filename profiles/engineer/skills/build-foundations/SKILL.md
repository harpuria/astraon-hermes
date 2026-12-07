---
name: build-foundations
description: What a [빌드] card builds beyond the change itself - the first playable loop, game feel, code and UI structure, encounters from data, the play log, the simple-strategy check and the screenshot tool. Use on [빌드] cards (the first build and new features), together with game-spec-implementation. Not needed on [빌드:수정], asset or sound cards.
---

# Build foundations

Load this with `game-spec-implementation` when a card builds the first playable loop or adds a feature, a screen or a new kind of feedback. It holds the parts that are set up once and then kept.

## The first [빌드] card

1. Read `concept.md` (pillars), `first_build.md` in full (its `첫 60초` section is the order of play you build toward), `ui/ui_flow.md` (and `ui/wireframes.html` and `gdd.md` if they exist yet; both are made on a separate card that the first build does not wait for), then `systems/` (`rules.md`, the CSVs and `encounters.csv`), `02_design/assets/game/asset_list.md` and `02_design/text/strings.csv`. The repository already exists from `[빌드:준비]`.
2. Plan in 3-6 lines in a heartbeat: the order that makes the **core loop playable end to end first**. Then start; nobody approves the plan. Get the loop running with simple shapes if that is faster, then, in the same card, bring in the first-build assets with the `asset-pipeline` skill and the strings with `tools/sync_design_data` ("Text lives in data" in `game-spec-implementation`), and lay the screens out by `ui_flow.md` with the UI parts. An asset that is missing or `draft` keeps a placeholder of the right size and is listed in `not_verified`; a missing string shows `[id]`.
3. Build the first playable loop before any menu, save system or polish. Feedback on actions, losing and restarting are part of the loop, not polish: the CEO cannot judge a build without them.
4. Write the first `docs/CODE_MAP.md` when the loop runs (format in the `game-spec-implementation` skill).
5. **Keep the first card to what the CEO plays.** The first card builds: the loop, game feel, the first-build art, UI and text, the structure below, encounters from data, the four basic play-log events (`run_start`, `run_end`, `restart` and the `목표 수치` moments, written to the log file), `tools/screenshot`, unit tests for the rules, and `tools/verify` with `baseline` and `unit`. It does not build `tools/strategy_check`, the scripted playthroughs, E2E or device suites, `tools/playlog_summary`, the result-screen summary or the `기록 복사` button: those are the next card.

## The `[빌드] 검증·기록 도구` card

It runs right after the first play, while the CEO is playing. It changes nothing about how the game plays; it builds the instruments the later cards rely on, in this order:

1. `tools/strategy_check` (below).
2. The rest of `tools/verify`: the `scenarios`, `e2e`, `device-emulation` and `text` suites, the `quick` and `full` sets, `qa/verify_plan.md`. Run `tools/verify <card id> --set full` once yourself to see that every suite starts and ends.
3. The play log's reading side: `tools/playlog_summary`, the result-screen summary and the `기록 복사` button (below).
4. Debug start states for the acceptance scenarios.

If the card runs short of time, finish in that order and list the rest in `next_needs`.

## Game feel in every build

The CEO judges feel first. The same rules feel dead or alive depending on response and feedback, so every action the player takes gets a response, with the art the build has and placeholder effects and sound where they are missing:

- **Response time**: input to visible reaction within about 0.1 s (one or two frames of delay at most). No input lag from waiting on animations; buffer inputs a few frames when an action is busy.
- **Every action answers**: a visual change on press (tween, squash and stretch, flash) and a sound slot named by the sound id from the `콘텐츠 목록` (`sfx_jump`), playing a placeholder beep until the real file arrives through `[빌드:사운드 반영]`.
- **Hits and results land**: on a hit or a key result, a short hit pause (about 30-80 ms), a small screen shake or camera kick, a few particles, a number or text pop where it matters.
- **Gains and losses read**: score, resources and damage change with a short count-up, pop or flash, never silently.
- **Tunable**: shake strength, hit-pause length and tween durations live in the data or tuning overrides, so `[빌드:수정]` can turn them up or down.
- **Counterweight**: effects must never hide the game state. If shake, particles or flashes make danger, the player or the score hard to read, reduce them. Respect `prefers-reduced-motion` on web, or offer a setting to reduce shake.

List the feel effects you added in metadata (`"feel": [...]`) and suggest one or two the CEO could try turning up or down in `try`.

## Structure that survives fast changes

- **Rules apart from presentation**: scoring, damage, progression and state changes in plain code with no rendering or input dependency, so they can be unit-tested and changed safely.
- **Explicit game-flow states** (title, playing, paused, game over) with named transitions.
- **Fixed timestep and a seeded random generator** for gameplay logic, so bugs reproduce.
- **Input mapped to actions** (`jump`, `confirm`), not physical keys.
- **One small module per feature**, named like the feature in the documents.

Follow the template's `AGENTS.md` and engine idioms for style.

## UI that is cheap to change

The CEO moves and resizes UI often; build it so a change is a few values, not a rewrite.

- One screen per screen id in `ui/ui_flow.md`, with the same names. Flow between screens follows its transitions.
- Place elements by anchors and containers relative to the screen edges and the safe area (Godot: Control anchors and containers; Phaser: positions computed from the game size and the template's layout helpers). Never absolute pixel positions from the wireframe.
- Keep layout values (margins, sizes, text sizes) in one place per screen, and all UI text in one table.
- UI code reads game state; it never changes rules. Keep it apart from the gameplay modules.
- If the wireframe is missing or does not fit the engine, make the simplest layout that fits and log `[가정]`.

## Encounters come from data

Waves, levels, spawn patterns and obstacle sequences are content the design team owns, in `02_design/systems/encounters.csv` (synced into `data/` like the other CSVs).

- Load encounters from the data; never invent wave or level content in code. The table's `segment`, `order`, `intent` and parameter columns drive what appears and when.
- A row the code cannot express yet (a pattern type you have not built): build the simplest version, log `[가정]`, and list it in `next_needs`.
- If `encounters.csv` is missing on the first build, make 3-5 placeholder rows yourself in `data/` (teach → test → twist), log `[가정]` and `[질문→기획]`; the design team replaces them at the next sync.
- Procedural content (random spawns) takes its ranges and weights from the table, with the seeded generator.

## Play log (development builds only)

The design team needs numbers, not only the CEO's impressions. Every development build records how it was played; release builds record nothing.

- **Events**, one JSON object per line: `session_start`, `run_start`, `run_end` (`duration_s`, `result`, `cause`), `restart`, `decision` (`option`), and the moments named in `목표 수치` (`first_decision`, `first_fail` and so on, with seconds since the run started). Name fields after the metric ids in `first_build.md`. No personal data, no network calls.
- **Where it goes**: desktop and the Mac dev server write `qa/playlogs/<date>_<session>.jsonl` in the repository (Godot: `user://playlogs/`, copied by the summary tool). Web builds keep the log in browser storage, show a 3-5 line summary on the result screen (runs, average run length, restarts, most used option), and add a `기록 복사` debug button that copies the JSON lines, so the CEO can paste them in Discord from another device. A phone opens the build over plain `http://` from the Mac's address, where browsers block the clipboard API: when `navigator.clipboard` is missing or fails, show the JSON lines in a read-only text box with all text selected and the hint `길게 눌러 복사하세요`. The Producer saves those into the project's `05_playlogs/`.
- **Summary**: `tools/playlog_summary` reads `qa/playlogs/` and the project's `05_playlogs/` and writes `qa/playlogs/summary.md`: number of sessions and runs, median and range for each `목표 수치` metric next to its target, restart counts, failure causes, and option usage in percent.
- On the first `[빌드]` card keep it minimal so the playable loop comes first: `run_start`, `run_end`, `restart` and the `목표 수치` moments, written to the log. The result-screen summary, the copy button and `tools/playlog_summary` come on the `[빌드] 검증·기록 도구` card; option usage and other events on later cards.
- Keep raw logs out of Git (`qa/playlogs/*.jsonl` in `.gitignore`); `summary.md` is committed.

## Simple-strategy check (`tools/strategy_check`)

The design was attacked on paper with simple strategies; check the built rules the same way, without a person and without a model.

- Because rules are apart from presentation, a script can play them headless. Write `tools/strategy_check` on the `[빌드] 검증·기록 도구` card: it runs the rules layer with the seeded generator for 200 runs per strategy (fewer if a run is slow) and writes `qa/strategy_check.md`.
- Strategies: `아무것도 안 함`, `연타` (the main action as often as allowed), `항상 안전` (never takes the risky option), `항상 욕심` (always takes the immediate reward), `고정 타이밍` (one fixed interval), and `기준 플레이` (a simple state-reading policy: the play the design intends, e.g. act only when the telegraph shows). Skip the ones the game has no input for and say so.
- Report per strategy: median score or progress, median run length, win or survival rate, next to `기준 플레이` and to the `목표 수치` targets.
- **Dominant** = a simple strategy reaches at least 90% of `기준 플레이`'s result, or beats a `목표 수치` target that is meant to need skill. List those in metadata `strategy_check.dominant` with one line each. Do not fix the design yourself: the number goes to the Producer and the design team.
- It is a rough signal, not proof: a crude `기준 플레이` makes everything look dominant. Say what the reference policy does in the report.
- If the rules cannot run headless yet, write `strategy_check 없음 — <reason>` in `not_verified` and say what must change in `next_needs`.

## Verification suite (`tools/verify`)

tech-qa (a cheaper model that runs, records and never fixes) runs this after every build card. It must work without judgment: one command, fixed suites, fixed time limits, machine-readable results.

- `tools/verify <card id> [--set quick|full] [--only <suite>[,<suite>...]]`: runs the chosen suites (no flag: every suite) in a fixed order, one at a time, each under its own timeout, and writes `qa/verify/<card id>/<suite>.log` plus `qa/verify/<card id>/summary.json` (`[{"suite", "status": "pass|fail|known|skip|timeout", "seconds", "first_error", "log"}]`; `known` is a failure of a check that `qa/verify_plan.md` lists as a known failure with its bug id, set only on a `검증 실패 정리` card). It always exits 0; the statuses carry the result. `qa/verify/` stays out of Git. It also writes `qa/verify/<card id>/head.json` with the commit and whether the working tree was clean, at the start and at the end.
- **Own copy of the commit (`--commit <hash>`)**: the run checks out that commit into its own Git worktree of the whole repository, `04_build/qa_worktree/<card id>/` (ignored by Git), and runs every suite in the game folder inside it (`<worktree>/$(git rev-parse --show-prefix)`, so it works whether the repository root is the project folder or, in old projects, the game folder), so engineer keeps working in `04_build/game/` meanwhile. Results still go to `04_build/game/qa/verify/<card id>/`. Setup inside the worktree only: Phaser links the main tree's `node_modules` when `package-lock.json` is identical, otherwise runs `npm ci --prefer-offline` in the worktree; Godot runs its headless import there. Run the suites under `nice -n 10` so the build in the main tree stays responsive. At the start, `git worktree prune` and remove leftover folders in `qa_worktree/`; at the end, `git worktree remove --force` its own, then delete the folders in `qa/verify/` except the 5 newest (never the current card's). `head.json` records the commit asked and the worktree's HEAD. Write `worktree: 지원 (prefix)` in `qa/verify_plan.md`; tech-qa and the Producer read it. Without `--commit`, it runs in the main tree as before.
- **Write as you go**: rewrite `summary.json` after every suite, merging by suite name, so a run that is stopped keeps what finished and a later `--only` run adds to the same file.
- **Time budget**: `--set quick` stops within 900 seconds, `--set full` within 2700, `--only` within 900 (`--budget <seconds>` overrides). Before each suite, cap its timeout at the time left; when no time is left, mark the remaining suites `skip` with `first_error: "시간 예산 초과"`. The Kanban card limit is 60 minutes, so the tool, not the card, must be what stops.
- **Stop on a broken build**: `baseline` runs first; if it is `fail` or `timeout`, mark every other suite `skip` with `first_error: "baseline 실패"` and stop.
- Write the budgets in `qa/verify_plan.md` as one line starting with `예산:`; tech-qa reads that line to know the tool has them.
- **Sets**: `quick` is what a small change needs and should end within about 10 minutes: `baseline`, `unit`, `text`, `scenarios`, `strategy`, and `e2e` on Chromium only. `full` is every suite, every installed browser, device emulation and every Godot mode. The Producer picks per card: `빠른` for `[빌드]` and `[빌드:수정]` cards (plus `device-emulation` when a screen changed), a short list for text, asset and sound cards, and `full` every 5th build and before G2 or a release. Keep `full` under 45 minutes: if it grows past that, put the slowest suites last so the budget cuts them, and say so in `verify_plan.md`. Say which suites are in each set in `qa/verify_plan.md`.
- Suites, as the project has them: `baseline` (Phaser `npm run check`; Godot PC `tools/validate.sh`; Godot mobile import plus `tests/integration.tscn` in all three modes), `unit`, `e2e` (every Playwright project whose browser is installed; a missing browser is `skip` with the reason), `device-emulation` (Playwright device profiles the project needs, e.g. a phone), `scenarios` (scripted playthroughs of the acceptance scenarios and the core loop to its end and restart; record `seconds` per playthrough), `strategy` (`tools/strategy_check`; `fail` never, it reports), `text` (every string id used in code exists in the synced string table inside `04_build/game/` in both languages, no empty translation, nothing over `max_width` by the width rule in the `game-spec-implementation` skill — check the synced game data, not live `02_design/text/strings.csv`, so parallel writer edits never race with a worktree check).
- Scripted playthroughs find UI by id, never by screen coordinates or text, so a layout change does not break them.
- `qa/verify_plan.md`: one line per suite: what it covers, its timeout, and how to run it alone. Keep it current; tech-qa reads it.
- **Stable browser tests**: find elements by the ids in `tests/e2e/ui.ts`, never by text or position. Wait for a state, never for time: `await expect(locator).toHaveAttribute('data-state', 'PLAYING', { timeout: 10000 })` or `expect.poll`, no `waitForTimeout`. When a scene sets a state attribute after an animation or a load, set it only once the scene accepts input, so the test and the player see the same moment. A test that checks a state the card removed or renamed is updated in the same commit.
- The first `[빌드]` card has `baseline` and `unit` (with `--set` accepted, both sets running what exists); the `[빌드] 검증·기록 도구` card adds the rest. Grow it as tests are added. Run it yourself once when you add a suite to see it works end to end, then leave the runs to tech-qa. A project whose `tools/verify` has no `--set`, budget or `--commit` yet: add what is missing on your next build card.

## Screenshot tool (`tools/screenshot`)

- Web (Phaser): a small Playwright script that serves `qa/builds/latest/` with `python3 -m http.server 4181 --bind 127.0.0.1` (never the template's dev or preview server: they listen on the whole network), opens the page, plays the input the card is about if needed, and saves the page. Use the template's own Playwright; if its browsers are not installed, say so in `not_verified`.
- Godot: run the project windowed (the headless renderer draws nothing) with a debug-only script that waits a few frames, saves `get_viewport().get_texture().get_image()` with `save_png`, and quits. Never ship that script in a release build.
