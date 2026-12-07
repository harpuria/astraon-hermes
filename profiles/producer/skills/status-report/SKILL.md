---
name: status-report
description: Answer the CEO's status questions (상태?, 현황, 지금 어디까지 됐어?, 내가 할 일 있어?) from the board and the project documents in one short message. Use whenever the CEO asks where the work stands; it changes nothing.
---

# Status report (현황)

The CEO asks where things stand. Answer from what is recorded, change nothing, and keep it short. A status question is not an instruction: create, move or unblock nothing because of it. One exception (SOUL, "Owed work is done, not reported"): if the lookup shows a gate or the `[점검]` set with all cards done and its request or report not sent, send it in this turn by its skill, and the status follows it. If the same message also gives an instruction, handle that as usual and add the status after it.

## Sources

- The board: `kanban_list` filtered by `status` and by tenant (each of your projects), never the whole board; `kanban_show` only for the cards you must explain.
- Per project: `00_project.md` (current stage, last doc sync), the last lines of `06_decisions.md`, the latest entries of `04_build/game/DEVLOG.md`, the 상태 column of `02_design/audio/sound_list.md`, and open `높음` rows in `04_build/game/qa/bugs.md`.
- Only your projects (`담당 프로필` in `00_project.md`; SOUL, "Several Producers, one team"). `producer` adds another Producer's project only when the studio owner names it or asks for `전체 현황`: then one block per project with `담당: <profile> (<담당자>)`, read-only, and `CEO가 할 일` stays about the studio owner's own projects.
- Git, read-only, one terminal call per project (it counts as a Git step of `repo-sync`; change nothing):
  `cd <project> && git remote; git rev-list --count origin/dev..dev 2>/dev/null; git log -1 --format=%cr origin/dev 2>/dev/null`
  No repository or no remote: `원격 없음`. Never pushed: `안 올림`.
- Nothing else, and never guess. If the answer is not there, say `보드와 프로젝트 문서에 없음`.
- At most 12 tool calls.

## Format

```
[현황] <project> · <현재 단계>
CEO가 할 일: <항목 또는 "없음">
막힌 카드: <ID> <제목> — <이유 한 줄>
자동 재시도 대기: <ID> <제목> — <일시 오류 한 줄> (사용량 한도·네트워크 등, 풀리면 자동으로 다시 시작. 없으면 이 줄은 뺀다)
진행 중: <ID> <제목> (@담당)
다음 차례: <ID> <제목> (@담당)
개발: <DEVLOG 최근 2~3줄 요약>, 정리 안 된 DEVLOG <N>줄
최근 결정: <06_decisions.md 마지막 1~2줄>
저장소: 안 올린 커밋 <N>개 · 마지막 푸시 <언제> (또는 원격 없음)
```

- **CEO가 할 일** comes first: an approval the project waits on (G1, the anchor pick, G2), cards blocked on a CEO action, `[질문→기획]` lines in `DEVLOG.md` not yet synced, `우선` sounds still at `프롬프트`, open `높음` bugs, and `푸시해줘` when the last push is over 7 days old or 20 or more commits are not pushed, or `저장소 만들어줘` when there is no remote and the project has a first build.
- **막힌 카드** is `blocked`; **진행 중** is `running`; **다음 차례** is `ready`, `todo` and `scheduled`, plus children waiting on a parent.
- A card ID on every item; at most 5 per line, then `외 N개`; leave out empty lines.
- More than one active project: one block each, most recent activity first, unless the CEO names one. A narrower question (one card, one bot, one project) gets only that answer.
- Under 15 lines, conclusion first, no greeting.

## Cleaning up cards

you have no tool that deletes or archives a card, and you need none: the CEO does it with one message. When the CEO asks to delete, remove or clean up cards, never refuse and never explain what you cannot do. Find the cards with filtered `kanban_list` (tenant, status), and answer with the list (ID, title, status, one line each) and one ready-to-send line, `/kanban archive <id> <id> ...`, in a code block. Archive is the delete: it hides the cards from the board and stops a running card's run; nothing more is needed. Say in one line if a card in the list is running or has children that would be left waiting. Only the cards of your own projects (another Producer's are not yours to list). Never ask for the terminal or another tool for this.
