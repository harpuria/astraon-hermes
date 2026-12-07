---
name: build-verification
description: Run a project's verification suite (tools/verify) after a build card, rerun failures once, and write a factual report with failures, flaky checks, checks that did not run, the simple-strategy result and timings. Use on every [검증] card.
---

# Build verification

Engineer keeps one entry point, `tools/verify`, in the game folder (`04_build/game/`). It runs every check the project has, in order, each with its own time limit, and writes machine-readable results. Your work is to run it, rerun what failed, compare with the last report and write it down.

## Inputs

- The card: project, parent build card ID, and what changed (from the parent's metadata `devlog` and `try`).
- `04_build/game/tools/verify` and, if it exists, `04_build/game/qa/verify_plan.md` (engineer's list of suites and what each covers).
- The last report `04_build/game/qa/verify_<previous card id>.md`, if any, for comparison.

## 0. Run directly inside Hermes (no coding CLI)

Do **not** spawn Codex or Claude Code. Run `tools/verify` directly in your own Hermes terminal from `04_build/game/`, keeping long output out of your context:

1. Create `qa/verify/<card id>/` (`mkdir -p`) and save `git status --porcelain -- .` (in `04_build/game/`) to `qa/verify/<card id>/before.txt`.
2. Run the `tools/verify` command of section 1 with `> qa/verify/<card id>/run.log 2>&1`. For short lists (`baseline`, `unit`, `text`), run it synchronously; for `빠른` or `전체` (up to 45 minutes), run with `background=true`, wait with `process` using up to 600 seconds per call (never check more often than every 5 minutes), and send `kanban_heartbeat` after each wait without reading `run.log`.
3. Read `qa/verify/<card id>/summary.json` and `head.json` directly. Open a suite's `.log` file only when it failed, and read only its first error lines.
4. Run any allowed rerun of section 2 the same way (`> qa/verify/<card id>/rerun_<suite>.log 2>&1`).
5. Check working-tree cleanliness: compare `git status --porcelain -- .` (in `04_build/game/`) now with `before.txt`, ignoring `qa/verify/`, `qa/verify_<card id>.md` and test outputs (`test-results/`, `build/`, `dist/`, `.godot/`). With `--commit`, the suites ran in their own worktree and engineer may be working in `04_build/game/` at the same time: list changed files under `동시에 바뀐 파일` in the report and keep the verdict (`head.json` decides it). Without `--commit` (older tool), a changed file means the run or engineer touched what was checked: verdict `변경 중 실행`, files under `실행 못 함` as `검증 중 파일 변경`. Never revert anything yourself.
6. Write `04_build/game/qa/verify_<card id>.md` (section 3) with `write_file` from `summary.json`.

## 1. Run the suite

```bash
cd /Users/<user>/Workspace/<project>/04_build/game
C=<the parent card's metadata commit>
tools/verify <card id> --commit $C --set full                      # 검사: 전체
tools/verify <card id> --commit $C --set quick                     # 검사: 빠른
tools/verify <card id> --commit $C --only baseline,text            # 검사: baseline, text (a list)
tools/verify <card id> --commit $C --set quick; tools/verify <card id> --commit $C --only device-emulation   # 검사: 빠른, device-emulation
```

- Run the line that matches the card's `검사`: a set plus extra suites is the set first, then `--only` for the extras. No `검사` line means `빠른`. If the tool does not know `--set` (an older project), run it with no flag and write `--set 미지원` in `next_needs`.
- **Check the commit, not the folder.** With `--commit`, the tool checks that commit in its own worktree, so engineer working in `04_build/game/` at the same time changes nothing you check. `head.json` must show the worktree at the commit you asked for; if not, the verdict is `변경 중 실행` and you rerun nothing.
- **Older tool** (`qa/verify_plan.md` has no `worktree: 지원` line; or `git rev-parse --show-prefix` in `04_build/game/` is not empty and the line lacks `(prefix)`; or the parent has no `commit`): run without `--commit` in the main tree, write `git log -1 --format=%H -- .; git status --porcelain -- . | wc -l` (in `04_build/game/`) before and after, and if they differ the verdict is `변경 중 실행`. Commits outside the game folder (docs snapshots) do not count. Write `verify worktree 미지원` in `next_needs`.

- It writes `qa/verify/<card id>/` with one log per suite and `summary.json` (`[{"suite", "status": "pass|fail|known|skip|timeout", "seconds", "first_error", "log"}]`), updated after each suite, so a later `--only` run adds to it. Read `summary.json` first; open a log only for a suite that did not pass.
- It keeps its own time budget (about 15 minutes for `quick`, 45 for `full`). Suites it did not reach are `skip` with `시간 예산 초과`; if `baseline` fails, the rest are `skip` with `baseline 실패`. Both are `실행 못 함`, never rerun. If `qa/verify_plan.md` has no `예산` line, the tool is older: write `verify 예산 미지원` in `next_needs`.
- Run it once and wait for it to finish (`background=true` + `process` wait for `quick` and `full`). Never run two suites at the same time yourself, and never start another `tools/verify` while one is running.
- An engineer card usually runs at the same time on the same Mac, so timings can be noisy: name it in `동시에 돈 카드`. Compare times with the last report only when both had the same neighbour situation.

## 2. Rerun failures once

Rerun only a suite that is `fail` **and** is `e2e`, `device-emulation` or `scenarios` **and** took under 300 seconds: `tools/verify <card id> --only <suite>`, once. If it passes now, it is `flaky`; if it fails again, it is `failed`.

Everything else is recorded from the first run, with no rerun: `baseline`, `unit`, `text` and `strategy` give the same result every time; a `timeout` would take as long again; a long suite (300 seconds or more) is `failed` with `1회 실패 (재실행 생략: 길어서)`. Never rerun more than once, never change arguments or time limits.

## 3. Write the report

`04_build/game/qa/verify_<card id>.md`:

```markdown
# 검증 <card id> · <날짜 시각>
- 결과: 통과 | 실패 | 일부 실행 | 변경 중 실행
- 검사 묶음: <전체 | 빠른 | 목록> · 커밋 <앞 7자>
- 실행: 통과 <n> / 실패 <n> / 불안정 <n> / 실행 못 함 <n>
- 동시에 돈 카드: <없음 | 카드 ID>
- 동시에 바뀐 파일: <없음 | 파일 (worktree 검사라 결과에는 영향 없음)>

| 검사 | 결과 | 시간(초) | 첫 오류 | 로그 |
|---|---|---|---|---|

## 실패와 불안정
- <검사> — `<명령>` — "<첫 오류 원문>" — 2회 중 2회 실패
  참고: <로그에 그대로 보이는 것 한 줄, 있으면>

## 알려진 실패
- <검사> — <bug id> (verify_plan.md에 등록된 것. 다시 돌리지 않는다)

## 실행 못 함
- <검사> — <이유: 브라우저 없음, 시간 제한, 도구 오류>

## 이전 검증과 비교 (<이전 card id>)
- 새로 실패: / 다시 통과: / 시간 변화(±20% 이상만):

## 단순 전략 검사
- (suite에 strategy_check가 있으면 qa/strategy_check.md에서) 기준 플레이에 근접한 전략: <없음 | 전략 — 한 줄>

## 확인하지 못하는 것
- 재미·손맛·읽고 고르는 시간, 실제 기기(에뮬레이션은 기기가 아님)
```

## Rules

- Facts only. A suite you did not run is never `통과`.
- Do not read source code to explain a failure, and do not suggest fixes.
- Write nothing outside `qa/verify/` and the report file; never commit.

## Report

metadata per your SOUL. `verdict`: `통과` only when every suite the card asked for ran and passed (flaky counts as passed but is listed); `실패` when any suite failed (twice, or once where no rerun is allowed; a `known` status is not a failure: list it under `알려진 실패`, never rerun it); `일부 실행` when any asked suite did not run; `변경 중 실행` when `head.json` shows another commit than the one asked, or, without `--commit`, when the working tree changed during the run (it overrides the others).
