---
name: env-check
description: Run the studio environment check with eight [점검] cards (research tools, design writing, parent-to-child auto start, image generation, sound effects, game text, development tools, verification) and report what the CEO must fix. Use when the CEO says 환경 점검, before the first project, or after models, providers, templates or Hermes change.
---

# Environment check (환경 점검)

Only `producer` runs it (the environment is the studio owner's). Another Producer asked for it replies `환경 점검은 스튜디오 대표 채널에서 해요` and creates no card.

Run it when the CEO asks ("환경 점검", "환경 점검 해줘"), before the first project when `/Users/<user>/Workspace/_studio/env-check/result.md` does not exist, and after the CEO changes models, providers, templates or Hermes versions. It finds one-time setup problems before they block real cards. It needs no project name.

1. Make sure `/Users/<user>/Workspace/_studio/env-check/` exists: list the folder first; only if it is missing, write an empty `.keep` into it. Never write a `.keep` that already exists (bootstrap.sh makes it; Hermes refuses to overwrite a file this turn has not read, and that refusal is not a problem).
2. Create eight `[점검]` cards in one turn. Workspace for all: `/Users/<user>/Workspace/_studio/env-check/`, tenant `_studio`. `idempotency_key`: `_studio:env-check:<profile>:<날짜>`. Every card body ends with: "점검 카드다. 막지 말고, 실패한 항목은 결과 표에 그대로 적고 부분 완료로 끝낸다. 아무것도 설치하거나 로그인하지 않는다(시스템·전역 설치, brew, 브라우저 설치 금지). 단, engineer 카드만 점검 복사본 안 `npm ci`를 설치 금지의 예외로 반드시 실행한다(다른 카드는 `npm ci`를 실행하지 않고 engineer가 설치한 것을 쓴다). 결과 표는 `항목 | 결과(OK/FAIL/SKIP) | 근거(명령·오류 원문) | CEO가 할 일`. 설치된 스킬 목록은 스킬 도구(skills_list)로 확인한다." The cards for researcher, game-designer, systems-designer and writer also say: "명령과 코드는 실행하지 않는다(터미널·python·execute_code 금지). 파일 도구만 쓴다. 막힌 도구는 FAIL이 아니라 SKIP과 이유로 적는다." The art-director and sound-director cards say instead: "터미널은 만든 파일을 옮기는 데만 쓴다(mkdir -p, mv -n, ls). 그 밖의 명령과 코드는 실행하지 않는다. 막힌 도구는 FAIL이 아니라 SKIP과 이유로 적는다."

| Card | Assignee | Parent | What it checks | Deliverable |
|---|---|---|---|---|
| `[점검] 조사 도구` | researcher | none | 2 web searches and 1 page read on a public store page work; sources can be cited | `env-check/researcher.md` |
| `[점검] 기획 쓰기` | game-designer | none | can read `00_project.md`-style files and write in the workspace; lists its installed skills | `env-check/game-designer.md` |
| `[점검] 자식 카드 자동 시작` | systems-designer | `[점검] 기획 쓰기` | that it started by itself when its parent finished (write the start time and the parent's finish time; if the parent was already done when this card was created, the start alone is the check: OK with that note, never SKIP); lists its installed skills | `env-check/systems-designer.md` |
| `[점검] 이미지 생성` | art-director | none | the provider and model the tool reports (expected provider: OpenAI through the Codex login, `openai-codex`; the model is only recorded, never compared or a FAIL: each project's `style_guide.md` sets its own model later, and art-director has no guide to compare with here; another provider, or a missing or expired Codex login, is a FAIL with the CEO's fix: `hermes -p art-director auth add openai-codex`, then `hermes gateway restart --all`), then a second call that passes the first image as a reference (`reference_image_urls`) and records whether references work. First, one `image_generate` call (a plain red circle on flat magenta, square), moved into `env-check/art/test.png` the SOUL way (terminal: `mkdir -p` the folder, `mv -n`, `ls -l`). The item is OK when the file is there, FAIL if the move fails (quote the error); then record whether `vision_analyze` can describe it and the size it reports; the provider error quoted if any; lists its installed skills. The size is recorded, never a FAIL: image models pick their own sizes and engineer resizes assets on import | `env-check/art-director.md`, `env-check/art/test.png` |
| `[점검] 사운드` | sound-director | none | writes a two-row sample `env-check/sound_list.md` (one effect, one music track) in the `sound-prompts` format; then one `elevenlabs_sound_effect` call ("a single soft UI click", 0.5 seconds) moved into `env-check/audio/sfx_test.<ext>` the skill way (terminal: `mkdir -p`, `mv -n`, `ls -l`; a failed move is a FAIL with the error quoted). Records whether the tool is in its tool list, the model and format it reported, and any error quoted (a missing tool or key is a FAIL with the CEO's fix: install the `elevenlabs-sound-effects` plugin on sound-director and set its key, README); lists its installed skills | `env-check/sound-director.md`, `env-check/audio/sfx_test.*` |
| `[점검] 문구` | writer | none | writes three sample strings (one UI label, one choice, one story line) in Korean and English to `env-check/strings_sample.csv` in the `game-text` column format, each inside its `max_width` (Hangul counts 2, Latin 1; counting by hand is the check, the build `text` suite is not writer's and gets no row); lists its installed skills | `env-check/writer.md`, `env-check/strings_sample.csv` |
| `[점검] 검증 실행` | tech-qa | `[점검] 개발 환경` | in engineer's Phaser copy (`env-check/engineer/phaser-web-template/`), runs `npm run test` and `npx playwright --version` without installing anything (it never runs `npm ci` and writes no row about it), writes nothing but its own result file, and confirms it can read `node_modules` engineer installed; then `codex --version`, `codex login status`, `claude --version`, `claude auth status`, and one run of the CLI it would pick in that copy (Codex: `codex exec --skip-git-repo-check --sandbox workspace-write -c sandbox_workspace_write.network_access=true "Run npm run test and report only the exit code"`; Claude Code: `claude -p "Run npm run test and report only the exit code" --max-turns 3 --allowedTools 'Bash(npm run test*)'`) recording whether it ran (FAIL with the CEO's fix if neither CLI is installed and logged in: tech-qa verifies through them); lists its installed skills and whether the bundled `codex` and `claude-code` skills are among them | `env-check/tech-qa.md` |
| `[점검] 개발 환경` | engineer | none | see below; `max_runtime_seconds: 3600` | `env-check/engineer.md`, `env-check/engineer/web.png` |

Copy the engineer checklist below into the card body word for word (do not summarize it). The engineer card body lists these checks, and says: "`npm ci`는 점검 복사본 안에서만 허용한다(프로젝트 안 의존성이라 설치 금지에 해당하지 않는다). 명령은 `npm run`·`npx`로 실행해 복사본의 도구를 쓴다(PATH의 Hermes 내장 eslint·tsc·vite를 쓰지 않는다)."
- `node -v` (the major version in `phaser-web-template/.nvmrc`), `npm -v`, `git --version`, `git config user.name`, free disk space
- Godot: `godot --version` or `/Applications/Godot.app/Contents/MacOS/Godot --version` is 4.7.2; export templates for 4.7.2 exist under `~/Library/Application Support/Godot/export_templates/` for the platforms the studio ships: Android, iOS, macOS and Windows. Linux and Web are not used (CEO decision): their absence is never a FAIL, even though the PC template has Linux presets
- the three templates exist in `/Users/<user>/Workspace/_studio/game-templates/` with their commit (`git -C <template> rev-parse HEAD`); a missing one is a FAIL with the CEO's fix `./bootstrap.sh` (GitHub login: `gh auth login`)
- copy each template (rsync without `.git`, `node_modules`, `.godot`, `build`, `dist`, `test-results`, `playwright-report`) into `env-check/engineer/<template>/` and run its baseline check from the `bootstrap-game-from-template` skill (Phaser: `npm ci` and `npm run check`; Godot mobile: headless import and `tests/integration.tscn`; Godot PC: `tools/validate.sh`); record pass or the first error lines
- `ffmpeg -version` (needed to bring sound files into games; if missing, CEO: `brew install ffmpeg`)
- Playwright browsers installed for the Phaser copy (Chromium, Firefox and WebKit, each at the version its Playwright needs: compare the copy's `node_modules/playwright-core/browsers.json` after `npm ci` (never the original template's, which can be stale) with `~/Library/Caches/ms-playwright/`; a mismatch is a FAIL with the CEO's fix `./astraon browsers` (run in the package folder; it installs the revisions of the template's Playwright version; other revisions already in the cache belong to other projects and are not a problem)); when they match, run `npm run test:e2e` once in the copy and record it as OK or FAIL with the first failing test; if so, save one screenshot of the running page to `env-check/engineer/web.png`
- Phaser copy, the way the CEO will open builds: `npm run build:standalone` (plain `npm run build` stops without a target), create `tools/play_web.command` from the bootstrap skill and copy the output to the copy's `qa/builds/latest/`; serve it with `python3 -m http.server 4181 --bind 127.0.0.1 --directory <copy>/qa/builds/latest` in the background, open `http://127.0.0.1:4181/` with Playwright (console errors? save `env-check/engineer/web.png`), then stop the server. Never use `file://`, never bind the server to the network
- the Mac's Wi-Fi address for phone play: `ipconfig getifaddr en0` (or `en1`); empty means the CEO plays web builds on the Mac only until Wi-Fi is on
- a template's own check failing on the untouched copy is a template problem: mark it `FAIL (템플릿)`, quote the first failing check, give the suspected cause and a suggested fix, and never change the template or the copy
- create `tools/check_hardcoded` in the Phaser copy from the bootstrap skill and run it with macOS `awk` on `src/game` (warnings are fine)
- Godot: `godot` on PATH or not (not a FAIL; scripts use the full path or `GODOT=`), and which platforms the 4.7.2 export templates include (a missing Linux or Web template is not even a note)
- coding CLIs (engineer codes through them, so at least one is required; the one matching engineer's model is expected): `codex --version`, `codex login status`, `claude --version`, `claude auth status`, and whether engineer's skill list has the bundled `codex` and `claude-code` skills; FAIL when neither CLI is installed and logged in, with the CEO's fix (`npm install -g @openai/codex` then `codex login`, or `npm install -g @anthropic-ai/claude-code` then `claude`); never log in, never print tokens
- lists its installed skills

Common to every card (put it in each body): "설치된 스킬 목록: `skills_list`가 안 보이면 `tool_search`로 찾아 쓰고, 그래도 없으면 `~/.hermes/profiles/<프로필>/skills/` 폴더 이름으로 확인한다. 어느 방법이든 이름을 확인했으면 OK. 점검 범위 밖 항목(실제 기기, 휴대폰 접속, Godot 내보내기, 카드에 없는 검사)은 결과 표에 쓰지 않고 맨 끝 '확인하지 않는 것' 한 줄에만 적는다."

3. Check the board as notices arrive. When all eight cards are done or failed, write the report yourself in that same turn (never as a card: Producer cards have failed with `retained by owner` and blocked); compare each card's skill list with this table (missing skills are a FAIL: reinstall the package; extra skills are fine; only whether these names are present counts: a returned count that differs from the names the card wrote down is never a FAIL or SKIP) and write `env-check/result.md` as one self-contained report someone can read without the card files (it is shared outside the studio for review):

```markdown
# 환경 점검 결과 <YYYY-MM-DD HH:MM>
## 요약
- 결과: OK <n> / FAIL <n> / SKIP <n> (SKIP은 카드가 하려 했지만 못 한 것만; 범위 밖 항목은 세지 않는다) · 자식 카드 자동 시작: 됨/안 됨 · tenant 필터: 됨/안 됨
- CEO가 할 일: (FAIL마다 한 줄)
## 프로필별 결과
### <profile> (<card ID>, 상태)
| 항목 | 결과 | 근거 | CEO가 할 일 |
(that card's table copied row for row, every row, not only FAIL; then `스킬: 맞음` or the missing ones)
## 사전 점검
(the newest `env-check/preflight_*.md` file name and its 요약 lines, if one exists; otherwise `없음 (터미널에서 ./astraon check)`)
```

Copy evidence as the cards wrote it, but never copy a key, token or password: if a line holds one, write `<가림>` in its place. Also keep a dated copy `env-check/result_<YYYYMMDD-HHMM>.md` so earlier checks stay. Also check the tenant yourself: `kanban_list` filtered to tenant `_studio` must return the eight cards; if it does not, add the row `tenant 필터 | FAIL | <what came back> | 없음 (Producer는 카드 본문의 프로젝트 줄로 구분)` and from then on use the SOUL's fallback for board lookups.

| Profile | Expected skills |
|---|---|
| researcher | card-reporting, competitor-analysis, official-docs |
| game-designer | card-reporting, concept-options, ui-wireframe, design-critique, design-docs, doc-sync |
| systems-designer | card-reporting, progression-math, economy-balance, encounter-design, doc-sync |
| art-director | card-reporting, style-setup, first-build-assets, character-assets, ui-assets, vfx-assets, environment-assets, item-assets, concept-mockups, store-assets, asset-review |
| sound-director | card-reporting, sound-prompts, sound-effects |
| writer | card-reporting, game-text, store-copy |
| tech-qa | card-reporting, build-verification |
| engineer | card-reporting, bootstrap-game-from-template, game-spec-implementation, build-foundations, asset-pipeline, coding-cli |

4. Report to the CEO in one message (Korean, under 15 lines):

```markdown
### [환경 점검] <날짜>
- 결과: OK <n> / FAIL <n> / SKIP <n>
- 자식 카드 자동 시작: 됨 / 안 됨 (안 되면 Producer가 완료 알림 때 직접 연다)
- CEO가 할 일: (FAIL 항목만, 한 줄씩, 무엇을 하면 풀리는지)
- 템플릿 수정 필요: (FAIL (템플릿) 항목만, 원인과 제안 수정 한 줄씩, 없으면 생략)
- 다시 점검: CEO가 할 일을 끝낸 뒤 "환경 점검 다시"
```

Attach `env-check/result.md`, `env-check/art/test.png` and `env-check/engineer/web.png` (one `MEDIA:` line each): this also tests attachments in Discord, and the CEO can pass `result.md` on for review as it is. On "환경 점검 다시", create cards only for the profiles that had a FAIL.
