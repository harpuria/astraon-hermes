---
name: design-critique
description: Diagnose why a built game or mechanic feels flat or wrong and pick the smallest change that fixes it, using design smells, simple-strategy attacks and rule mutations. Use on a [상세] 피드백 해석 card, and when a [상세] card asks to review or rework an existing mechanic.
---

# Design critique

The CEO plays and says how it feels ("지루해", "답답해", "억울해", "연타만 하게 돼"). You cannot judge fun; you can find the structural cause behind the feeling and the smallest rule or number change that addresses it. One card, 1-2 changes, never a redesign.

For a game built on story, expression or contemplation, judge the experience it promises (pacing, clarity, mood, meaningful choices) and do not answer "지루해" by adding combat, rewards or progression.

## Inputs

- The CEO's words (quoted in the card) and earlier lines in `05_playtest.md`
- `first_build.md` ("목표 경험": the feeling the build is meant to give; `플레이로 확인할 것` with `아니라면 의심할 것`, the first suspects when the CEO's answer is no) and `concept.md` (design pillars)
- `gdd.md`, `systems/` and the latest `DEVLOG.md` lines: the game as built, not as planned
- The play log summary (`04_build/game/qa/playlogs/summary.md`), if there is one: compare it with `목표 수치` and use the numbers as evidence ("지루해" + 한 판 14초, 재시작 9회, 차지 공격 3% → 압도적 전략 의심). Few sessions are a hint, not proof; say how many runs the numbers come from.
- The simple-strategy check (`04_build/game/qa/strategy_check.md`, run by tech-qa's `[검증]` card), if there is one: a strategy listed as dominant is direct evidence for the Dominant strategy smell; say which one and by how much.
- `첫 60초` and `구간 의도` in `first_build.md` and `systems/encounters.csv`: where in the run the feeling arises, and whether that segment does what it was meant to.

## 1. Translate the feeling into smells

Start from the target experience: which part of "목표 경험" is the CEO not getting? Then check the smells that usually sit behind that feeling.

| Smell | Signal in the game as built | Usual feelings |
|---|---|---|
| Dominant strategy | one action or line wins in every situation; a simple strategy (do nothing, mash, always safe, always greedy, fixed timing) beats reading the game | 연타만 하게 돼, 생각할 게 없어 |
| No opportunity cost | the player can take everything; nothing is given up | 고를 게 없어, 다 똑같아 |
| Hollow loop | a reward does not feed the next step, or its feedback is unclear; the player cannot say what they are working toward | 왜 하는지 모르겠어, 목표가 없어 |
| Bare core is dull | with progress, unlocks and effects removed, the core action alone is not engaging | 처음엔 괜찮은데 금방 질려 |
| Treadmill | numbers go up but what the player does does not change | 똑같은 걸 반복해 |
| Complexity over depth | many rules, few real decisions | 복잡하기만 해, 헷갈려 |
| Missing or lying telegraph | danger or outcomes arrive without a readable warning, or the warning is wrong | 억울해, 운인 것 같아 |
| Weak feedback | actions get no visible or audible response; hits and results do not register | 밋밋해, 손맛이 없어 |
| Flat balance | every option is equally good everywhere, so picking one is meaningless and nothing feels powerful | 뭘 골라도 똑같아, 강해지는 느낌이 없어 |
| Punishment without teaching | failure costs a lot but the player cannot tell why they lost, or restarting is slow | 왜 죽었는지 모르겠어, 다시 하기 귀찮아 |
| Floor and ceiling | the first minutes demand too much (high floor), or there is nothing left to get better at (low ceiling) | 어려워서 못 하겠어 / 금방 다 알겠어 |
| Pacing wall | waiting or repeating jumps sharply between steps with nothing new to do | 답답해, 지쳐 |

Name 1-2 smells and the evidence (a rule, a value, a DEVLOG line). If none fits, say so and propose the smallest experiment instead of guessing.

## 2. Rework in order

1. **The tension**: which central trade-off of the game should this part express? If it expresses none, that is often the real problem.
2. **The decision**: is there still a real choice here, or has it collapsed into one dominant line, a coin flip or a no-op? For a claimed choice, name two situations where different actions are best for different reasons.
3. **The loop and the economy**: does the reward feed a larger loop? Are sources and sinks balanced? Is the feedback immediate and readable?
4. **The smallest lever**: find the failing dynamic and change the one rule or number that produces it. Prefer a number before a rule, and one rule before a new system.
5. **Opportunity cost**: if the player can take everything, bring back a budget or a cost.
6. **Isolation check**: describe the core loop with progress and effects stripped away, after your change. If it is still dull, you changed the wrong layer.

## 3. Rule mutations to reach for

When a number is not enough, change one rule and say what behavior it should change:

- **invert coupling**: the action that makes progress also creates danger, or danger becomes the resource
- **delay consequence**: move a cost or reward into the future so short- and long-term choices differ
- **cash-out**: stored value counts only when committed under risk
- **information**: show intent before it happens (telegraph), hide or delay something, or let acting reveal information
- **commitment**: prepare then commit; choose before the outcome; recovering costs a future chance
- **hazard into tool**: the hazard can be redirected or exploited instead of only avoided
- **reduction**: remove a variable, an option or a rescue action so the core action carries the game

## Output

For each change (at most 2), in the summary and in metadata `changes`:

- what changes: the rule, or the CSV id with the current value, the suggested value and the direction
- the smell it targets and the evidence
- what the CEO should feel afterwards, in one line, tied to "목표 경험"
- the cost or risk of the change in one line

Stay within the design pillars and the current scope. Never ask back, never add a new system, meta progression or content to cover a dull core. Numbers go to engineer as tuning overrides; systems-designer moves them into the CSVs at the next doc sync. metadata adds `"smells": [...]`.

Smell catalog and rework order adapted from saschb2b/skills (`game-design`, MIT License) and omer-metin/skills-for-antigravity (`game-design-core`, Apache License 2.0); simple-strategy attacks and mutations adapted from abagames/agentic-gamedev-skills (`exploring-game-design-space`, MIT License).
