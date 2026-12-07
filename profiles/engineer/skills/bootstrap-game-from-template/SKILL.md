---
name: bootstrap-game-from-template
description: Start a new game project from one of the studio's templates (phaser-web-template, godot-mobile-template, godot-pc-template). Use on a [빌드:준비] card, before writing any game code, and on a [빌드:수정] 템플릿 업데이트 card (bringing a newer template version into an existing game). Copies the template into the project's 04_build folder, applies the template's own APPLYING procedure, records provenance and runs the baseline validation.
---

# Bootstrap a game from a studio template

Every game the studio builds starts from one of the CEO's templates. The templates already contain the boot flow, save, settings, audio, scene transitions, service adapters and regression tests. Rebuilding any of that by hand wastes time and drifts from the studio's standard, so **never scaffold a project from scratch**.

Each template documents its own rules. This skill only covers what is specific to the studio: which template to pick, where it lives, where the game goes, and what to report.

## 1. Pick the template

Use the template the card names, or the one in `00_project.md`. Otherwise choose by platform; if the platform is not clear either, block the card with `kind: needs_input`.

| Platform | Template | Engine |
|---|---|---|
| Web / browser / HTML5 / CrazyGames | `phaser-web-template` | Phaser + TypeScript + Vite, Node from its `.nvmrc` |
| Mobile (Android / iOS) | `godot-mobile-template` | Godot 4.7.2, GDScript |
| PC (Windows / macOS / Steam) | `godot-pc-template` | Godot 4.7.2, GDScript |

## 2. Where things are

| What | Path on the CEO's Mac | Access |
|---|---|---|
| Templates (kept up to date by the CEO) | `/Users/<user>/Workspace/_studio/game-templates/<template>/` | read-only |
| Game repository | `/Users/<user>/Workspace/<project>/04_build/game/` | read-write |
| Design documents and assets | `/Users/<user>/Workspace/<project>/02_design/` | read-only |

You run directly on the CEO's Mac, so "read-only" is a rule you keep, not something the system enforces. If a template folder is missing, block the card with `kind: capability` and the missing path; the CEO runs `./astraon setup` (or `./astraon templates`) from the studio package (it clones the private templates into `~/Workspace/_studio/game-templates/`). Never download or clone them yourself.

`<project>` is the project name the card gives (lowercase English slug, for example `sky-hop`). Never work outside that project folder.

The template folders are read-only. Do not `git pull`, edit or delete anything there; the local copy is the version the CEO approved.

## 3. Copy and initialize

1. Record the template's provenance before copying:
   ```bash
   T=/Users/<user>/Workspace/_studio/game-templates/<template>
   git -C "$T" rev-parse HEAD
   ```
2. Refuse to copy into a folder that already has files. If the target exists and is not empty, the game was already bootstrapped: skip to step 5 (validation), or block with `kind: needs_input` if that is unexpected.
3. Copy without the template's Git history and caches. The project folder is already a Git repository on branch `dev` (the Producer created it) and the game folder gets no `.git` of its own. If `git -C <project folder> rev-parse --show-toplevel` does not print the project folder, stop before copying and block with `next_needs`: `프로젝트 Git 없음` (the Producer sets it up and unblocks the card). Never run `git init` here.
   ```bash
   mkdir -p "$DEST"
   rsync -a --exclude .git --exclude .godot --exclude node_modules --exclude build --exclude dist "$T/" "$DEST/"
   cd "$DEST" && git add -A -- . && git commit -qm "chore: bootstrap from <template> <commit>" -- .
   ```

   `DEST` is the absolute path of `04_build/game` inside the project folder.
4. Open `$DEST/AGENTS.md`, then follow `$DEST/docs/template/APPLYING.md` from its "configure the game" step onward (the get-and-copy steps are already done above). That document is the source of truth for:
   - which files to keep, replace or never touch,
   - which config values to change (name, ids, orientation, feature switches),
   - where game code goes (`src/game/` for Phaser, `game/` for Godot),
   - how to record provenance in the game's `AGENTS.md`.

   Take the values from the card (chosen concept, platform) and from `02_design/concept.md`; `first_build.md` and `gdd.md` may not exist yet because the design cards run at the same time. Leave anything unknown at the template default and log `[가정]`. Turn off template features the scope does not need (ads, billing, store, game services) instead of deleting their code.
5. Create `DEVLOG.md` with today's date and `- [구현] 템플릿 <template> <commit>로 시작`, `tools/sync_design_data` (copies `02_design/systems/*.csv` into `data/` and, when `02_design/text/strings.csv` exists, turns it into the template's string format; see "Text lives in data" in the `game-spec-implementation` skill), `qa/bugs.md` (the empty table from the `game-spec-implementation` skill), `tools/verify` with the `baseline` suite (accepting `--set quick|full`, `--only` and `--commit`, with the time budget and the worktree run) and an empty `qa/verify_plan.md` (contract in the `build-foundations` skill; add `qa/verify/` to `.gitignore`), `docs/CODE_MAP.md` (the format from the same skill, filled in for the template as configured: commands, the data flow, the modules that exist), the folders `qa/evidence/` and `qa/playlogs/` (each with a `.gitkeep`; add `qa/playlogs/*.jsonl` to `.gitignore`), and `tools/check_hardcoded` with exactly this content (`chmod +x`; set the default folder to `src/game` for Phaser or `game` for Godot):

   ```sh
   #!/bin/sh
   # 게임 로직 안의 숫자 리터럴을 경고만 한다(종료 코드는 항상 0). 수치는 data/의 CSV에서 읽는다.
   # 사용: tools/check_hardcoded [폴더]   (Phaser: src/game, Godot: game)
   DIR="${1:-src/game}"
   [ -d "$DIR" ] || { echo "check_hardcoded: $DIR 없음"; exit 0; }
   find "$DIR" -type f \( -name '*.ts' -o -name '*.gd' \) ! -path '*/data/*' ! -path '*/tests/*' ! -name '*.test.ts' | sort | while read -r f; do
     awk -v F="$f" '
     { line = $0
       sub(/\/\/.*/, "", line); sub(/#.*/, "", line)
       gsub(/"[^"]*"/, "", line); gsub(/\047[^\047]*\047/, "", line)
       s = line
       while (match(s, /[A-Za-z_]*[0-9]+(\.[0-9]+)?/)) {
         tok = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
         if (tok ~ /^[A-Za-z_]/) continue
         if (tok == "0" || tok == "1" || tok == "2" || tok == "0.5" || tok == "1.0" || tok == "0.0") continue
         printf "%s:%d: %s\n", F, NR, $0; n++; break
       }
     }
     END { if (n) printf "%s: 숫자 리터럴 %d줄\n", F, n > "/dev/stderr" }' "$f"
   done
   exit 0
   ```

   For `phaser-web-template`, also create `tools/play_web.command` with exactly this content (`chmod +x`). It is how the CEO opens web builds, on the Mac and on a phone on the same Wi-Fi:

   ```bash
   #!/bin/bash
   # 최신 웹 빌드(qa/builds/latest)를 띄운다. 같은 Wi-Fi의 휴대폰에서도 열린다. 끝내려면 이 창에서 Ctrl+C.
   cd "$(dirname "$0")/.." || exit 1
   DIR="qa/builds/latest"
   PORT=4180
   if [ ! -f "$DIR/index.html" ]; then echo "빌드가 없습니다: $DIR"; read -r -p "Enter를 누르면 닫힙니다"; exit 1; fi
   if command -v lsof >/dev/null 2>&1 && lsof -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
     echo "참고: 4180 포트가 이미 사용 중입니다(이전 게임 창이 열려 있을 수 있음). 빈 포트를 찾습니다."
     for p in 4182 4183 4184 4185 4186 4187 4188 4189 4190; do
       lsof -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1 || { PORT="$p"; break; }
     done
   fi
   IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)
   echo "Mac:    http://127.0.0.1:$PORT"
   if [ -n "$IP" ]; then echo "휴대폰: http://$IP:$PORT   (같은 Wi-Fi)"; else echo "Wi-Fi 주소를 찾지 못했습니다. Mac에서만 열립니다."; fi
   echo "끝내려면 Ctrl+C (켜 둔 동안 같은 Wi-Fi의 기기는 이 빌드를 볼 수 있습니다)"
   (sleep 1; open "http://127.0.0.1:$PORT") &
   exec python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIR"
   ```

   Check `.gitignore` with `read_file` and append missing lines with `patch` or `write_file` (never via a terminal command containing `.env`, which hits `approvals.deny`) under `# Astraon 스튜디오` (never remove the template's lines): `.cli/`, `qa/builds/`, `qa/verify/`, `qa/playlogs/*.jsonl`, `.DS_Store`, `.env`, `*.key`, `*.keystore`, `*.jks`, `*.p12`, `*.mobileprovision`. Then commit: `chore: configure <project> from template`. Exported builds, `node_modules/`, `.godot/`, `dist/` and `build/` must never be committed; if `git status` shows any, add them to `.gitignore` too.

## 4. Validate the untouched scaffold

Run the template's baseline checks **before** writing game code, so a later failure is clearly yours and not the template's.

| Template | Setup | Baseline check |
|---|---|---|
| phaser-web-template | `npm ci` (Node from `.nvmrc`) | `npm run check` (lint, format, unit tests, build) |
| godot-mobile-template | `GODOT=/Applications/Godot.app/Contents/MacOS/Godot` if `godot` is not on PATH | `"$GODOT" --headless --path . --editor --import --quit`, then `"$GODOT" --headless --path . --scene res://tests/integration.tscn` (also with `-- --disabled` and `-- --native`) |
| godot-pc-template | same `GODOT` | `GODOT="$GODOT" tools/validate.sh` |

Godot is locked to 4.7.2. Check `"$GODOT" --version` first. If 4.7.2 is not installed, block the card with `kind: capability`; never use another version and never install software system-wide yourself.

Pass means exit code 0 and no `SCRIPT ERROR`, `Parse Error` or failed checks in the summary (Godot can exit 0 after script errors, so read the log). If the untouched template fails, block the card with the log in a comment: the template needs fixing by the CEO, not by you.

Playwright E2E (`npm run test:e2e`) needs Playwright's browsers (Chromium, Firefox and WebKit). Run it if they are installed; if only some are, run those projects (`--project chromium`), name them in `checks` and list the rest under `not_verified`. CEO fix: `./astraon browsers` in the studio package folder (or `npx playwright install chromium firefox webkit` in the repository).

## 4-1. Updating an existing game (`[빌드:수정] 템플릿 업데이트`)

The CEO updated the templates in `_studio/game-templates/` (`./astraon templates`) and wants this game to follow.

1. Read the game's recorded template and commit (its `AGENTS.md` provenance or the first `DEVLOG.md` line) and the template's current `git -C "$T" rev-parse HEAD`. Same commit: finish at once, `상태: 완료 — 이미 최신`.
2. List what changed: `git -C "$T" log --oneline <old>..HEAD` and the template's `docs/template/CHANGELOG.md` entries between the two versions.
3. Follow the template's own update procedure in `$T/docs/template/APPLYING.md` (its section on updating a derived game) step by step. It decides which files are template-owned and may be replaced, and which belong to the game (`src/game/`, `game/`, the game's config and save schema) and must never be overwritten. Never copy the whole template over the game.
4. Dependency or engine version changes: apply only what the template's `DEPENDENCIES` and CHANGELOG say, with the template's lockfile; no other upgrades.
5. Commit each step separately, run the baseline validation (section 4), record the new provenance (template and commit) where APPLYING says, and add `- [구현] 템플릿 <template> <old> → <new>` to `DEVLOG.md`.
6. Anything the procedure leaves to a decision (a conflict in a template-owned file the game changed, a removed API the game uses): keep the game's version, list it in `open_questions`, and finish as `부분 완료`.

## 5. Limits

- Desktop or headless checks do not verify Android, iOS, Windows or macOS builds, signing, stores or real devices. Never claim them; the CEO exports and tests on devices.
- Do not upgrade the engine or dependencies, and do not add new ones unless the card asks.
- Do not put signing files, store ids or secrets in the repository.
- Do not push. Commit locally only.

## 6. Finish the card

Add an empty first scene with input mapped to actions so the next `[빌드]` card starts from a running game. Then report by `card-reporting`: metadata adds `"template": "<name> <commit>"`, `"repo": "<absolute path>"` and `"run"` (`npm run dev:standalone` for Phaser, which needs no external SDK, or open `project.godot` in Godot 4.7.2 and press F5); list e2e without Playwright browsers and devices under `not_verified`.
