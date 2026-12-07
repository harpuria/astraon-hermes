---
name: coding-cli
description: How engineer hands code writing to Codex or Claude Code through Hermes's bundled codex and claude-code skills. Use on every card that changes game code; engineer plans, reviews, builds, tests and commits.
---

# Coding through Codex or Claude Code

You do not type game code yourself. For every change to code (scripts, scenes, tests, tools), you write the task, hand it to a coding CLI, then review, build, test and commit the result. You still edit or run by hand what is not code: `DEVLOG.md`, `config/tuning_overrides.json`, `qa/` reports and lists, `.gitignore`, files a skill gives you word for word (`tools/check_hardcoded`, `tools/play_web.command`), and import cards (`[빌드:문구 반영]`, `[빌드:사운드 반영]`, `[빌드:에셋 반영]`) where existing sync/processing tools finish with no code or layout change needed.

The mechanics (flags, PTY, background runs, the `process` tool) are in Hermes's bundled skills: load `codex` or `claude-code` before the first run on a card. This skill only adds the studio's rules on top of them; where the two differ, this skill wins.

## 1. Pick the CLI

The coding model is chosen apart from your own model: you plan and review, the CLI writes the code, so a lighter model for you never lowers the code. Only your model's provider picks the CLI.

1. The card or `00_project.md` names it (`CLI: codex`, `CLI: claude-code`, optionally with a model and effort: `CLI: claude-code sonnet high`): use it, filling what it leaves out from the table.
2. Otherwise by your own model (the `Model:` line of your system prompt, minus any provider prefix before the last `/`):

| Your model | CLI | Normal card | Small card (`규모: 작음`) |
|---|---|---|---|
| starts with `claude-` (Anthropic) | Claude Code (`claude-code` skill) | `--model opus --effort medium` (`opus` always means the newest Opus) | `--model sonnet --effort medium` |
| starts with `gpt-` (OpenAI) | Codex (`codex` skill) | `-m gpt-6.2-sol -c model_reasoning_effort="medium"` (the newest GPT Sol) | `-m gpt-6.1-terra -c model_reasoning_effort="medium"` |
| anything else | Claude Code if logged in, else Codex | the flags of that CLI's row | the flags of that CLI's row |

The CEO updates the GPT model IDs when newer ones come out. A small card whose change turns out bigger than its card says (a new screen, a new rule, more than a few files), or whose tests still fail after two fix rounds on the small model, moves to the normal-card flags once; write `"size_raised": "<reason>"` in metadata. A small card that only changes data files needs no CLI at all (`game-spec-implementation`, "Small cards").

Never swap the named model for another one. Effort: the card's value if given, otherwise the table's `medium`.

If the chosen CLI is not installed, not logged in (`codex login status`, `claude auth status`), rejects the model or fails to start: if it rejected the model, run it once more without the model flag (its configured default) and note `모델 거부: <id>` in metadata; otherwise try the other CLI once with its table flags. If both fail, write the code yourself for this card, and put `"cli_refused": "<cli> <model> — <first error line>"` in metadata and one line in the summary's second line; the Producer passes it to the CEO. Never log in, install or update a CLI yourself.

## 2. Before the run

- Work in the game folder (`04_build/game/`) only, with nothing uncommitted there (`git status --porcelain -- .` empty): commit first, so the CLI's change is one reviewable diff. The Git repository may be the whole project; run every Git command from the game folder with `-- .`.
- Install dependencies yourself (`npm ci` etc.) before the run; the CLIs run without network.
- Write the task to `04_build/game/.cli/<card id>-<n>.md` (add `.cli/` to `.gitignore` once). A self-contained task:
  - the feature or fix in one paragraph, and the card's done criteria word for word;
  - the files to read: `AGENTS.md`, `docs/CODE_MAP.md`, the absolute paths of the `02_design/` sections the card lists;
  - the studio's code rules that apply (from `game-spec-implementation` and, on `[빌드]`, `build-foundations`): numbers come from `data/` CSV or `config/tuning_overrides.json`, player text only from the strings file by id, layout values in one place, update `docs/CODE_MAP.md` when the structure changes, add or update tests;
  - the checks to finish with, in the CLI's own run: the template's fast check (Phaser `npm run check`) and the unit tests; on a failure, fix and rerun, at most two rounds, then stop and report what still fails as printed. The browser smoke is not the CLI's: you run it after the CLI ends (below);
  - the limits: change only files inside `04_build/game/`; outside it, read only the files listed above; do not install, update or log in to anything; do not commit, push or deploy; stop and say so if the task needs any of that.
- One run per feature. Split a card into several runs rather than one huge prompt.
- Never write secret-looking words in the command line itself: the engineer approvals deny list matches the whole command. Always pass the task file, never the text: `"$(cat .cli/<file>)"` or stdin.

## 3. Run it

**Codex** (`codex` skill): `pty=true`, `workdir` = the repository.

```bash
codex exec --skip-git-repo-check --sandbox workspace-write -m <model ID> -c model_reasoning_effort="<effort>" \
  --output-last-message .cli/<file>.result.md "$(cat .cli/<file>)" > .cli/<file>.log 2>&1; echo "exit $?"; cat .cli/<file>.result.md
```

Long tasks: `background=true`, then wait on it with `process`. Never `--dangerously-bypass-approvals-and-sandbox`, `--yolo` or `--sandbox danger-full-access`: nothing isolates the CEO's Mac. If `workspace-write` fails to start, switch to Claude Code (step 1), do not loosen the sandbox.

**Claude Code** (`claude-code` skill, print mode only): `workdir` = the repository.

```bash
claude -p "$(cat .cli/<file>)" --model <model> --effort <effort> --max-turns 40 --output-format json \
  --allowedTools 'Read,Edit,Write,Glob,Grep,Bash(npm run *),Bash(npx tsc *),Bash(git status*),Bash(git diff*),Bash(git log*),Bash(tools/*),Bash(/Applications/Godot.app/Contents/MacOS/Godot *),Bash(godot *)' \
  --disallowedTools 'WebFetch,WebSearch,Bash(git push*),Bash(git commit*),Bash(npm install*),Bash(sudo *)' \
  > .cli/<file>.json 2>.cli/<file>.log; echo "exit $?"
python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));print(d.get("subtype"),d.get("num_turns"));print(d.get("result",""))' .cli/<file>.json
```

Either way, only the CLI's final summary enters your conversation; the full output stays in `.cli/` (read its tail only if the summary is missing).

Long tasks: run it with `background=true` and wait on it. Never `--dangerously-skip-permissions`, never `--permission-mode bypassPermissions`, never `--bare`, no interactive tmux sessions.

**While it runs**: wait with `process` using the longest wait the tool allows, up to 600 seconds per call (never check more often than every 5 minutes), and send `kanban_heartbeat` after each wait; read no output until it ends. A run that passes 40 minutes: stop it, keep what is usable, and finish the card as `부분 완료` or ask the Producer to split it (`next_needs`).

## 4. After it finishes

- Review every change yourself, file by file: `git diff --stat -- .` first, then `git diff -- <file>` for each file worth reading (skip generated files and lockfiles). Revert anything outside the task, anything that hardcodes a number or player text, and any file outside `04_build/game/`.
- Build, run the tests and run the game yourself; the CLI's own claims count for nothing. When the change touches a screen, a scene flow or UI ids, run the browser smoke on Chromium yourself in the terminal (`tools/verify <card id>-pre --only e2e` with Chromium only, or `npx playwright test --project=chromium` where `tools/verify` does not exist yet); on a failure, give the CLI a follow-up task with the first error (fix the game or the test), at most two rounds. Output to log files, only the tail or first error into the conversation (SOUL, "Keep long output out of the conversation"). A failure: write a short follow-up task with the error and run the CLI again (at most 2 follow-ups per feature), then fix the rest by hand only if it is a few lines.
- Commit with your own message, add the `DEVLOG.md` line, and record `"cli": "<cli> <model>"` and `"cli_runs": <number>` in metadata.
- Quote nothing from the CLI's output into the card that contains a path outside the repository or anything that looks like a key or token.
