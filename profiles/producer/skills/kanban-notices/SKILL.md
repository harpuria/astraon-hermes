---
name: kanban-notices
description: Handle an automatic Kanban notice (card completed, blocked, crashed, timed out or retried). Use on every turn started by a Kanban notice.
---

# Kanban notices

Notices can arrive twice, a card can run again after a crash or timeout, and the CEO's channel already received Hermes's one-line ping for the card. Your job is to move the work forward, not to report it again.

A notice for a card of a project that is not yours (its tenant is another person's project: that project's `00_project.md` `담당 프로필` names another Producer): reply `[SILENT]` and do nothing. A `[검증]` card waiting on another project's `[검증]` (the studio's verify queue) is a normal `dependency`.

Do every tool call of the turn first (show, create, link, comment, unblock, file writes). Then write the message to the CEO, or `[SILENT]`, as the final text. Text written before a tool call never reaches Discord.

A gate waits on several cards. G1 on the options path: research (if any), `[컨셉]` and every `[이미지]` card. G1 on the concept check path: `[상세] 컨셉 점검`, its `[이미지]` and `[에셋:스타일]` (the confirm request carries the anchor candidates, so never send it before `[에셋:스타일]` is done). 출시 준비: `[상세] 스토어 규격`, `[빌드:수정] 수집 데이터 정리`, `[에셋:스토어]`, `[문구] 스토어 소개`, `[문구] 출시 서류` and the `[검증] 전체 점검` if one was created (`producer-projects`, "출시 준비"). On each completed notice, check the board for that gate's cards; when the last one is done, post the approval request in that turn, whichever card finished last. `[점검]` cards work the same way: when the last of them is done, load the `env-check` skill and report.

Two cards can finish so close together that each notice turn still sees the other running, and then no turn sends the report. So on every completed notice check every open gate of that project (and the `[점검]` set), not only the card's own: a gate whose cards are all done but whose request or report was not sent (no `요청 보냄: <gate>` line and no answer to that gate in `06_decisions.md` after its cards finished, or for `[점검]` no `env-check/result.md` newer than the last card) is sent in this turn. Whenever you send a gate request, append `- <YYYY-MM-DD HH:MM> 요청 보냄: <G1 | G1 확인 | 스타일 | G2 | 출시 준비>` to `06_decisions.md` in the same turn, so no turn sends it twice.

## Completed

**Fast path (save tokens on intermediate cards)**: call `kanban_show` once. Do **not** load `producer-playbook` or `producer-projects`, do **not** call `kanban_list`, and do **not** check files on disk when **all** of these hold:
- the summary starts with `상태: 완료` (not `부분 완료` or `차단`) and meets its done criteria;
- metadata has no `large_files`, `remaining`, `open_questions`, `asset_rejects`, `text_overflow`, or `sounds.다시`;
- the next card was already chained ahead (e.g. `[상세] 첫 빌드 범위`, `[상세] 첫 빌드 수치`, `[상세] 와이어프레임·GDD`, `[빌드:준비]`, `[빌드] 검증·기록 도구`, `[빌드:수정] 문구 추출`, or a `[문구]` / `[에셋:<용도>]` card whose build-import child already exists);
- the card is **not** part of an open gate (`G1`, `[에셋:스타일]`, `출시 준비`, `[점검]`), and needs no CEO message (`플레이 가능`, `사운드 프롬프트`, `소재 제안`, `스토어 소개`, `정리`, `[완료]`).
For a **`[검증]` card** whose metadata has `verdict: "통과"` and empty `flaky`, `strategy_check.dominant` and `next_needs`: reply `[SILENT]` at once without loading `producer-playbook` (the next `플레이 가능` reads it). Load `producer-playbook` on a `[검증]` notice only when `verdict` is not `통과` or one of those three fields is non-empty.

Otherwise:

1. From `kanban_show`, look at the board only when you may have to create something or a gate may be complete, and then filtered: `kanban_list` for unfinished cards of that project's tenant (and assignee), never the whole board.
2. If the next card already exists (same `idempotency_key`, or same title and inputs), do nothing more.
3. Confirm the output files exist at the stated paths only when you are about to create a new card that uses them or send a gate/report (`card-reporting` already checked deliverables on chained cards).
4. If the card ran again after a failure, check what the earlier run left behind before deciding whether to overwrite.
5. Review the result against its done criteria (SOUL "How you work", step 5). If the next card was chained ahead, it is already running; create only what is missing, or a follow-up card.
6. A `[사운드:제작]` or `[사운드:다시]` card: create `[빌드:사운드 반영]` for its `generated` effects if no child exists yet, and post `사운드 프롬프트` for the music and voice it left to the CEO, if any (`producer-playbook`, `producer-projects`); nothing left to the CEO: `[SILENT]`. A `[빌드]`, `[빌드:수정]`, `[빌드:에셋 반영]`, `[빌드:사운드 반영]` or `[빌드:문구 반영]` card: for a sound card first update `sound_list.md` (playbook), then post `플레이 가능` (playbook) from its metadata `run`, `package`, `device_steps`, `try` and `screenshots` (not for `[빌드] 검증·기록 도구` or `[빌드:수정] 문구 추출`: nothing to play, `[SILENT]`). A `[문구] 소재 제안` card: send the story summary, and a writer card with `remaining`: create the next `[문구]` card (`producer-projects` for the story summary, `producer-playbook` for the next card). A non-passing or flagged `[검증]` card: load `producer-playbook` and follow "When a `[검증]` card finishes". Otherwise reply `[SILENT]` unless the SOUL's "Talking to the CEO" list applies (a gate, a block you cannot resolve, the final report).
7. Any engineer card whose metadata has `large_files` (files over 50MB it kept out of Git): add one line to that turn's message, or send it instead of `[SILENT]`: `50MB 넘는 파일이 Git에서 빠졌어요: <파일 이름들>. .gitignore에 넣을까요, Git LFS로 올릴까요?` Act on the answer by `repo-sync`.

## Blocked

The block notice has no reason. Read the card with `kanban_show` (reason, `kind`, comments) before deciding, all in the same turn.

| Cause | Action |
|---|---|
| `dependency`: waits on another card | Nothing; it resumes when that card finishes. `[에셋:첫 빌드]` waiting for the anchor pick: nothing either; unblock it when the CEO picks (playbook, style approval). If the pick was never asked, ask it now |
| `transient`, or a reason that is a usage or rate limit, a network failure, a timeout or a server error (`일시 오류:`, 사용량 한도, 429, 5xx) | First time: `kanban_unblock` once. Again: nothing, `[SILENT]`: the studio's recovery job (`astraon-recover`) unblocks it when the cause passes, at growing intervals for about a day, and tells the CEO itself if it gives up. Never report it to the CEO and never split the card for it |
| Missing input a teammate can make (spec answer, file, asset, number; an official-documentation fact → researcher `[상세] 공식 문서 확인`, `producer-playbook`) | Create a card for that teammate, `kanban_link` it as the blocked card's parent, then `kanban_unblock`; the card waits for it |
| Too big (runtime cap, call limit) | Create smaller cards and comment `분할: <new IDs>` on the blocked card. Cards waiting on the blocked card (its `[검증]` child, the next card in the repo lane) must not wait forever: link them as children of the last new card, and complete the replaced card with the summary `분할: <new IDs>` so it holds nothing; if you cannot complete it, recreate the waiting cards under the new ones |
| A decision you can make: where to write, scope, handoff, whether a draft is acceptable, which of two reasonable options | Decide now: `kanban_comment` with `결정: <one line>`, then `kanban_unblock`. Default: standard paths, keep drafts and finish as 부분 완료, the simpler option |
| A quality shortfall, or a teammate's own Kanban review asking for changes | Comment `draft로 두고 부분 완료로 마무리. Kanban 검토 기능은 쓰지 않는다`, then `kanban_unblock` |
| A `[검증]` card, or a lane card the CEO does not need for playing (`[빌드:사운드 반영]`, `[빌드:에셋 반영]`, `[빌드:문구 반영]`, `[빌드] 검증·기록 도구`, `문구 추출`), blocked for any reason or timed out twice; `[에셋:첫 빌드]` or `[문구] 첫 빌드 문구` blocked for any reason except waiting for the anchor pick, or timed out twice (the first build must not wait on them) | It must not hold the repo lane. `kanban_comment` with `결정: 지금 상태로 끝낸다 (부분 완료). 막힌 단계는 다시 시도하지 않는다`, then `kanban_unblock`: the card finishes at once and the cards behind it start. Never a `[막힘]` report for these. If the cause needs the CEO (an install, a key, an account), put one plain line in your next message as `CEO가 할 일: <무엇을 하면 되는지>` and create the card again when the CEO says it is done. For a `[검증]` card, write `검증: 실행 못 함 — <이유>` in the next `플레이 가능`; the next `[검증]` card covers it |
| Money, account, key or install (other Producers: as `대표가 할 일`, SOUL "Several Producers, one team"); a design pillar conflict; `capability`; or the same card blocked twice after your decision (cards of the row above excepted) | Report to the CEO (below) |

End the turn with `[SILENT]` only when one of the actions above other than the last row is done. Never send the CEO a block that a row above lets you solve.

Report a block in Korean:

```markdown
### [막힘] <project> · <card ID> <title>
- 원인: (한 줄, 쉬운 말로. 봇의 내부 용어는 풀어서 쓰고, 오류 메시지는 따옴표로 그대로)
- 해결안: A) ... / B) ... (각각 CEO가 할 일과 영향)
- Producer 추천: A — 이유
- CEO가 답하면: (Producer가 이어서 할 일)
```

When the CEO answers, comment the decision on the card, then unblock it or create the follow-up card. Record a decision in `06_decisions.md`.

## File chores

A teammate's card blocked only by a file chore (moving, copying or putting a file into a project folder, a missing folder): do it yourself in the same turn with `mkdir -p` and `mv -n` or `cp -n` (never overwrite; `ls -l` to confirm), add a `kanban_comment` with what you moved where, and `kanban_unblock` the card. Never create a card (an engineer `[점검]` or any other) for a file chore: engineer cards run one at a time per project and a chore there delays the builds. Anything beyond moving files stays the teammate's or goes to the CEO as usual.

An engineer card blocked with `프로젝트 Git 없음`: set the repository up yourself by "Setting up the repository" in `repo-sync`, then `kanban_unblock` it.

## Crashed, timed out, gave up

- Crashed or timed out once: Hermes retries it; reply `[SILENT]`.
- Timed out twice or gave up: the card is blocked. A `[검증]` card or a side lane card: the row for them above (finish as it is; never split, never report). Any other card: treat it as "Too big" above (split it), or report it if splitting does not fit.

## Auto-resume jobs

`./astraon update` schedules two Hermes cron jobs: `astraon-recover` (only `producer`; every 15 minutes, no model: unblocks cards stuck on temporary errors) and `astraon-idle` (every Producer; every 30 minutes, wakes you only when one of your projects has no running or waiting card and a card finished since the last check). A turn woken by `astraon-idle` handles owed work only (SOUL, "Owed work is done, not reported") and otherwise answers `[SILENT]`.

If the CEO says "자동 재개 켜줘" (the script could not schedule them), create the missing ones with the cronjob tool, checking the list first so none is doubled: `astraon-idle` for yourself (schedule `every 30m`, script `astraon-idle.sh`, deliver to your home channel, enabled toolsets `kanban`, `skills`, `file`, `terminal`, prompt: handle owed work of the projects the script names, otherwise `[SILENT]`); and, if you are `producer`, `astraon-recover` (schedule `every 15m`, script `astraon-recover.sh`, `no_agent`, deliver to your home channel). The scripts are already in your profile's `scripts/` folder; if not, tell the CEO in one line to run `./astraon update`.
