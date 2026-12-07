---
name: retrospective
description: Measure how the studio actually ran on a project (time per stage, blocks, assumptions, feedback outcomes, remakes) and suggest 1-3 improvements to the bots' rules. Use when the CEO says 회고 or 회고해줘, and suggest it after every 5 build cards.
---

# Retrospective (회고)

The studio's rules were designed on paper. A retrospective checks them against what happened, with numbers, so the CEO can decide what to change. It reads; it creates no cards and changes no rules. It is your own work: no teammate card is needed.

## When

- The CEO says "회고", "회고해줘" (optionally with a project name or a period).
- After every 5th `[빌드]`, `[빌드:수정]` or `[빌드:에셋 반영]` card of a project, add one line to that `플레이 가능` message: `회고할 때가 됐어요 ("회고해줘")`. Do not run it unasked.

## Gather (read only)

Since the last retrospective (the last date in `07_retrospective.md`), or since the project started:

1. **Board**: `kanban_list` for the project's tenant (this is the one place where finished cards are listed; since the last retrospective only), then `kanban_show` on the cards you need. For each card: title prefix, assignee, created, started, finished, status, runs (retries), block `kind` and reason.
2. **Time per stage**: G1 request to G1 answer (the CEO), G1 answer to the first `플레이 가능`, each feedback message to the next `플레이 가능` (median and the slowest one), research and concept cards, the scope card, the first build card.
3. **Blocks**: count by `kind` and by profile; quote the reasons; mark which you resolved yourself and which went to the CEO.
4. **Engineer's guesses**: count `[가정]` and `[질문→기획]` lines in `DEVLOG.md` per build card. Many per card means the specs were thin.
5. **Feedback**: from `05_playtest.md`, the share of concrete vs feeling-only feedback; for each `[상세] 피드백 해석`, whether the CEO's next answer about that point was positive, negative or silent.
6. **Remakes**: `draft` assets in `asset_list.md`, `다시` sounds in `sound_list.md`, open bugs by severity in `04_build/game/qa/bugs.md`.
7. **Targets**: `qa/playlogs/summary.md` against `목표 수치` in `first_build.md`, if there is a play log.
8. **Cost signals** you can see: runtime caps hit, cards split, cards that ran twice.

Write only what the records show. Mark anything you inferred as `추정`.

## Write `07_retrospective.md` (project root)

Append a dated section:

```markdown
## <날짜> 회고 (<기간>, 빌드 카드 <n>장)
| 지표 | 값 | 메모 |
|---|---|---|
| G1 → 첫 플레이 | 3시간 10분 | 범위 카드 1시간 40분이 가장 김 |
| 피드백 → 다음 플레이 (중앙값 / 최장) | 25분 / 1시간 5분 | 최장은 피드백 해석 경유 |
| 막힘 | 4회 (capability 2, transient 2) | CEO까지 간 것 1회 |
| [가정] / 빌드 카드 | 평균 3.5 | 첫 빌드 9개 |
| 피드백 해석 적중 | 2/3 | |
| 다시 만든 에셋·사운드 | 에셋 2, 사운드 1 | |
| 열린 버그 | 높음 0, 보통 2 | |
| 목표 수치 | run_length 중앙값 41초 (목표 60~120초) | |

### 잘 된 것 (1-3)
### 막힌 것과 원인 (1-3)
### 개선 제안 (1-3)
- 무엇을: (어느 봇의 어떤 규칙)
- 왜: (위 표의 근거)
- 기대: (어떤 지표가 어떻게 바뀌어야 하는지)
```

## Report to the CEO (Korean, under 12 lines)

```markdown
### [회고] <project> · <기간>
- 한 줄 결론:
- 핵심 숫자 3개: G1 → 첫 플레이, 피드백 → 다음 플레이, 막힘 수
- 가장 큰 병목: (근거 한 줄)
- 개선 제안: 1) … 2) … (자세한 내용은 07_retrospective.md)
```

You do not change SOULs or skills; the CEO decides which suggestions to apply.
