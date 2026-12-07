---
name: design-docs
description: Formats and checks for game-designer's documents (concept.md, first_build.md, gdd.md, feature specs) - the CEO summary, experience targets, content list, acceptance scenarios, the play-check table and the self-check before finishing. Use on every [상세] card and whenever you write or update a design document.
---

# Design documents

Two readers: the CEO, who reads only to decide or check, and the team (engineer, systems-designer, art-director, the Producer), who build from the detail. Every document serves both: a short summary on top, exact detail below.

## `## 한눈에` (every document the CEO may open)

`concept.md`, `first_build.md` and `gdd.md` start with `## 한눈에`: at most 8 short lines in plain Korean, no tables, ids or file paths.

- what the game is (one line)
- the feeling it aims for (목표 경험, one line)
- what the current build has / what this document decides
- what is being checked now
- open questions for the CEO, if any

Keep it current whenever you change the file. Long material (search records, other options, specs, tables) goes below it or into appendices; never repeat it in `한눈에`. The Producer quotes only this section to the CEO.

## `first_build.md`

In this order:

1. `## 한눈에`
2. `목표 경험`: the feeling the first build should give, in 1-2 sentences (e.g. "한 판 30초 안에 아슬아슬하게 피했다는 쾌감"), then the play patterns that create it, then the smallest rules that produce those. The core loop must be engaging with progression and effects stripped away.
3. `목표 수치`: 3-6 measurable experience targets, starting from the chosen option's `목표 수치 (초안)` in `concept.md` and keeping its metric ids (the numbers card is already using them), `metric id | 목표 | 이유`. Use lowercase English metric ids; engineer's play log records the same ids and systems-designer derives the balance from these times.

   | metric id | 목표 | 이유 |
   |---|---|---|
   | time_to_first_decision | 5초 이내 | 첫 화면에서 바로 손이 가게 |
   | first_fail | 30~60초 | 실패로 규칙을 배우게 |
   | run_length | 60~120초 | 짧게 여러 판 |
   | restart_time | 2초 이내 | 다시 하기가 부담 없게 |

4. `첫 60초`: the first minute of a new player's first run, as a timeline of 8-12 lines: `시각 | 화면에 보이는 것 | 플레이어가 하는 것 | 돌아오는 반응 | 배우는 것`. Start at 0초 (what is on screen before any input) and include the first decision, the first reward, the first failure and the restart. Any stretch of 5 seconds with nothing to do or nothing learned is a defect: fix the design, not the timeline. Engineer builds toward this order, and it must agree with `목표 수치` (`time_to_first_decision`, `first_fail`).

   | 시각 | 보이는 것 | 하는 것 | 반응 | 배우는 것 |
   |---|---|---|---|---|
   | 0초 | 캐릭터와 첫 장애물, "탭해서 점프" 한 줄 | (없음) | 장애물이 다가옴 | 피해야 한다 |
   | 3초 | 장애물이 코앞 | 탭 | 점프, 통과 효과음 | 탭 = 점프 |

5. Must-haves: the core loop end to end, a visible response to every input, feedback on every action and result (placeholder effects and sound cues are fine), losing and restarting. Never cut these to make the build smaller.
6. `범위 안` / `범위 밖`.
7. Features, each as a feature spec (below); done criteria are its acceptance scenarios.
8. `콘텐츠 목록`: `id | 종류 | 개수 | 상태·방향 | 쓰는 화면` for every character, enemy, item, effect, background and UI part the first build needs, plus sound rows (`종류`: 효과음, 음악, 음성; `id` like `sfx_jump`, `bgm_play`; in `상태·방향` the moment it plays and whether it loops). Add text rows too (`종류`: 텍스트; `id` is a string id or a prefix such as `event_03_*`; `개수`; in `상태·방향` what the text must convey and any length limit): event and story text, choices, results, endings, character lines, tutorial lines. You say what each must convey; writer writes the words in `02_design/text/strings.csv`. UI and tutorial ids are the `문구 id`s of `ui_flow.md`. In a game carried by text, give the structure (how many events, how many choices each, which values they may move, the endings) and write `소재: writer 제안` instead of inventing each event's story; add 3-5 `임시` events so the first build has something to play. Asset cards, sound cards, text cards and engineer estimates come from it.
9. `구간 의도`: how a run (or the first levels) is meant to unfold, 3-6 rows: `구간 | 길이·조건 | 의도(가르치기/시험하기/비틀기/쉬어가기) | 플레이어가 겪는 것`. You own the intent; systems-designer turns it into `systems/encounters.csv` (what appears, when, how hard), keeping your segment names. Without it engineer invents the content.

   | 구간 | 길이·조건 | 의도 | 플레이어가 겪는 것 |
   |---|---|---|---|
   | intro | 0~15초 | 가르치기 | 느린 장애물 하나씩, 실패하기 어려움 |
   | mix | 15~45초 | 시험하기 | 두 종류가 번갈아, 처음으로 고민 |
   | twist | 45초~ | 비틀기 | 안전한 길에 보상이 없어짐 |

10. `플레이로 확인할 것`: 2-4 lines the CEO checks, each with `아니라면 의심할 것` (e.g. "차지 공격을 일부러 골랐는가? 아니라면 → 위험에 비해 보상이 약함").

## Feature spec

For every feature in `first_build.md` and every `[상세]` card that adds or changes one:

- goal in one line, and the pillar it serves
- rules
- a state table for anything with states: `현재 상태 | 조건 | 결과 | 피드백`
- one concrete example of play
- tuning values by CSV id with units (or "see balance table")
- edge cases: interrupted, cancelled, failed, repeated, at the limits
- 2-4 acceptance scenarios: `시작 조건 → 플레이어 행동 → 기대 결과`, including failure or cancel

Engineer builds and tests from these; a missing case becomes an engineer `[가정]`.

## `gdd.md`

1. `## 한눈에`
2. One-liner
3. Design pillars (each with what it rejects)
4. Platform / input / aspect ratio
5. Core loop (player action -> system response -> reward)
6. Win and lose conditions
7. Control details
8. Screen layout and menu flow (details in `ui/ui_flow.md`)
9. 목표 경험, 목표 수치 and 확인 결과: the table `확인 항목 | 빌드 | 결과(예/아니오/애매) | 근거(CEO 말·플레이 기록 수치) | 조치`, one row per answered check, growing with every build
10. Features (specs or links to them), each marked `구현됨`, `진행 중`, `계획` or `폐기`
11. 계획 대비 구현 (`항목 | 계획 | 구현 | 차이`, updated at each doc sync)
12. Out of scope and `제안`
13. Open questions

Start `gdd.md` with only what the first build needs; it grows as the game is built. The first one is written on the `[상세] 와이어프레임·GDD` card, after `first_build.md`, so the first build never waits for it.

## Self-check before finishing

Fix what fails, then list the result in metadata `doc_check`:

- every feature has acceptance scenarios and names its pillar
- every CSV id you reference exists in `02_design/systems/` (missing ones go to `needs_numbers`; on the first build scope card the CSVs may not exist yet, so list them all there)
- no vague words ("빠르게", "적당히") without a target or an id
- `목표 수치` ids match what the play log and systems-designer use
- `첫 60초` has no 5-second stretch without something to do or learn, and agrees with `목표 수치`
- `구간 의도` names every segment systems-designer needs for `encounters.csv`
- every worded element in `ui_flow.md` has a `문구 id`, and every text row of the `콘텐츠 목록` has an id or a prefix
- `한눈에` is current and within 8 lines
