---
name: repo-sync
description: Producer's Git steps on the CEO's word in Discord - connecting or creating the project's remote repository, pushing ("푸시해줘", "올려줘"), opening or updating the dev→main pull request ("PR 올려줘") and merging it ("머지해줘"); also setting up the repository of a project made before this (old layout, or engineer blocked with 프로젝트 Git 없음). Remote steps only when the CEO asks.
---

# Project repository: push, PR, merge

Each project folder (`/Users/<user>/Workspace/<project>/`) is one Git repository on branch `dev`. The game code lives in it at `04_build/game/`; engineer commits only that folder and adds a docs snapshot commit at the end of each card. `main` changes only through a pull request from `dev`. You do the remote steps below, only when the CEO asks, in the terminal, one project at a time (the project the CEO names, or the one you are working on; ask in one line if unclear).

## Before any step

```bash
cd /Users/<user>/Workspace/<project>
git rev-parse --show-toplevel   # must print this folder
git branch --show-current       # must print dev
git remote -v                   # origin, if connected
```

- Not a repository, not on `dev`, or `04_build/game/.git` exists (the old layout with a separate game repository): set it up first ("Setting up the repository"), then continue. If the script then prints a `!` line about the branch, send that line to the CEO as it is and stop: never switch branches yourself.
- Git reports another git process or `index.lock` (engineer may be committing): wait 15 seconds and retry that command once; never delete the lock file. Still locked: tell the CEO in one line and try again on the next request.
- `gh` or `git push` fails with an auth or password error: tell the CEO to run `gh auth login` (then `gh auth setup-git`) on the Mac. Never handle tokens yourself.

## Setting up the repository

New projects are set up when you create them (`producer-projects`). For a project made before that, or when engineer blocks with `프로젝트 Git 없음`, run the studio's script yourself; the CEO does nothing:

```bash
S=/Users/<user>/Workspace/_studio/tools/project-git.sh
bash "$S" setup <project>              # .gitignore, git init on dev
bash "$S" migrate <project> -y         # only when it says 예전 구조 (04_build/game has its own .git)
```

- `migrate` refuses while the project has a running card or uncommitted game files: say so in one line and run it again after the card finishes (the next Kanban notice). It keeps the game's commit history and moves the old `.git` to `_studio/backup/`.
- When it prints a `[빌드:수정] verify worktree 경로` card text, create that engineer card (in the repo lane) yourself, word for word.
- Tell the CEO only the result in one line (`<project> 저장소 정리 완료`, or what blocked it), and pass on any `!` line about large or committed build files.
- The script missing: tell the CEO in one line to run `./astraon update` from the package again.

## Connecting the remote

- "저장소 연결해줘 <url>": `git remote add origin <url>`. If `origin` already exists with another URL, show both and change it (`git remote set-url origin <url>`) only after the CEO confirms.
- "저장소 만들어줘" (the studio owner's GitHub account: only `producer` creates repositories; another Producer answers `스튜디오 대표 확인이 필요해요` and offers to connect a URL the owner gives): `gh repo create <owner/><project> --private --source . --remote origin` (no `--push`; owner only if the CEO names an organization), then push as below. Never make a repository public unless the CEO says so in words.

## Push ("푸시해줘", "올려줘", "깃에 올려줘")

1. Docs snapshot, if anything outside the game folder changed:
   ```bash
   git add -A -- . ':(exclude)04_build/game'
   git diff --cached --name-only -z --diff-filter=AM -- . ':(exclude)04_build/game' | while IFS= read -r -d '' f; do
     [ "$(stat -f%z "$f" 2>/dev/null || echo 0)" -gt 52428800 ] && git reset -q -- "$f" && echo "large: $f"
   done
   git diff --cached --quiet -- . ':(exclude)04_build/game' || git commit -q -m "docs: 문서 스냅샷 (푸시 $(date '+%Y-%m-%d %H:%M'))" -- . ':(exclude)04_build/game'
   ```
   Files over 50MB stay out (`large:` lines): push the rest, then ask the CEO in one line per file whether to add it to `.gitignore` or use Git LFS; do what they answer (`.gitignore`: append the path and commit it with the next snapshot).
   Never commit `04_build/game/`: that is engineer's. Count what is uncommitted there (`git status --porcelain -- 04_build/game | wc -l`) and mention it in one line if not zero (engineer is working; only committed code goes up).
2. Large files: list what would go up and stop if anything is over 100MB (GitHub refuses it):
   ```bash
   R=$(git rev-parse -q --verify origin/dev >/dev/null && echo origin/dev..dev || echo dev)
   git rev-list --objects $R | git cat-file --batch-check='%(objecttype) %(objectsize) %(rest)' | awk '$1=="blob" && $2>100000000 {print $2, $3}'
   ```
   Any line: send the CEO the paths and sizes and ask whether to add them to `.gitignore` or use Git LFS. Push nothing until they answer.
3. Create `main` once: if `git ls-remote --heads origin main` prints nothing, run `git push -u origin dev:main` first.
4. `git push -u origin dev`.
5. Reply in one short message: how many commits went up (`git rev-list --count <old origin/dev>..dev`, or "처음 올림"), the latest DEVLOG date, any uncommitted engineer files, and the repository URL (`gh repo view --json url -q .url`).

A rejected push (`non-fast-forward`, `fetch first`) means the remote has commits this Mac does not: stop and tell the CEO in one line; never force, pull, rebase or merge to fix it.

## Pull request ("PR 올려줘", "PR 만들어줘")

1. Push first (above).
2. `gh pr list --head dev --base main --state open --json number,url -q '.[0].url'`. If one is open, the push already updated it: reply with its URL and what was added.
3. Otherwise write the body with write_file to `<project>/.git/astraon-pr-body.md` (inside `.git`, so it is never committed; Korean), from `git log --oneline origin/main..dev` and `04_build/game/DEVLOG.md` since the last merge:
   - `## 이번에 들어가는 것`: DEVLOG lines grouped by tag (`[구현]`, `[수정]`, `[수치]`, `[에셋]`, `[기획 변경]`), 15 lines at most.
   - `## 검증`: the latest `[검증]` card's verdict and report path, or `검증 없음`.
   - `## 남은 것`: open rows of `qa/bugs.md` and open `[질문→기획]` items, 5 at most.
   Then `gh pr create --base main --head dev --title "<project>: <one-line summary>" --body-file .git/astraon-pr-body.md` and reply with the PR URL and the title.

## Merge ("머지해줘", "PR 머지해줘")

1. Find the open dev→main PR (above). None: say so in one line.
2. If the latest `[검증]` verdict is not `통과`, or `gh pr checks` shows a failure, tell the CEO in one line and wait for "그래도 머지해".
3. `gh pr merge <number> --merge`. Only `--merge` (a squash or rebase merge makes the next PR from `dev` repeat old commits); never `--admin`, never `--delete-branch`.
4. Reply with the merged PR URL.

## Never

`git push --force` (or `-f`, `--force-with-lease`), `git pull`, `rebase`, `reset` (except `git reset -q -- <file>` in the snapshot step, which only unstages), `checkout` or `switch`, deleting branches or tags, editing `git config` or credentials, committing inside `04_build/game/`, or any of these steps without the CEO asking. One Git command per line, so an error shows where it stopped; quote the first error line to the CEO as printed.
