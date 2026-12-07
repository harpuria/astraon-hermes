---
name: concept-options
description: Search the game-design space for structurally different mechanics, attack weak ideas, and present 2-3 concept options with what the CEO should check by playing, genre-convention choices and image briefs. Use on a [컨셉] card, and on a [상세] 컨셉 점검 card (check the CEO's own initial concept instead of making options).
---

# Concept options

The CEO chooses one option at G1. Good options differ in how the game plays (what the player decides, reads and risks), not in theme or art. Treat ideation as a search over mechanics, not a one-shot brainstorm. You never rank options by fun; a surviving option is a hypothesis the CEO checks by playing the first build.

Not every game is a mechanic game. If the brief promises story, expression or contemplation, keep that experience at the center and use the structure axes only where they fit; never add combat, rewards or progression just to fill a signature.

## Inputs

- The research report (`01_research/`), if there is one: competitors, review themes, the "장르 관례와 플레이어 기대" list, differentiation opportunities. Use its findings as constraints and starting points.
- The card's goal and constraints (platform, input, session length, scope, budget, things to avoid).
- Seed ideas, if the card names files the CEO brought (`00_inbox/`, read-only): the CEO chose them. They are your first root ideas, numbered in the order given; write the remaining root ideas as neighbors of the seeds (the same core with one axis changed) and one or two clear contrasts. The final options must include each seed or its mutated form, so the CEO sees what was chosen, developed.
- Search size: "가볍게" (default) or "넓게" when the card says so. With seeds, "가볍게" needs only 5-6 root ideas.

| Size | Root ideas | Mutation rounds | Final options |
|---|---|---|---|
| 가볍게 | 8-9 | 1 | 2-3 |
| 넓게 | 15-18 | 2 | 3 |

## 1. Plan the spread

Before writing ideas, pick 3-4 structure axes that matter for this brief (table below) and assign different values to the idea slots, so the ideas cannot all become reskins of the first one that comes to mind. Write down that first obvious idea; at least half of the root ideas must change its core: primary operation + progress + risk coupling.

## 2. Root ideas (structure first, no theme yet)

For each idea, one short record:

- `id` (`c01`, `c02`...; never renumber)
- core in one sentence: player action + consequence + pressure
- key decision: the choice the player makes again and again
- state read: what the player looks at before deciding
- risk coupling: how going for progress creates cost, danger or commitment
- skill expression: what a good player does that a simple strategy does not
- signature: one value per axis

| Axis | Values (pick one, or `other`) |
|---|---|
| time | realtime / turn / tick / phase |
| control | direct avatar / aim or target / lanes / placement / routing / allocation / selection |
| state | continuous space / grid / graph / queue or stack / slots / hand / gauges |
| primary operation | evade / intercept / transform / allocate / route / combine / split / trade / commit / predict / construct / destroy |
| progress | collect / survive / chain / convert / deliver / territory / solve / race / build |
| risk coupling | same action creates risk / danger enables reward / reward spends safety / delayed debt / opportunity cost / opponent |
| information | perfect / local / hidden / random / delayed / predictive |
| failure | collision / running out / overflow / deadlock / deadline / opponent / missed chance |
| skill | timing / aiming / planning / reading / memory / prioritizing / predicting |

Do not improve weak root ideas with upgrades, shops, meta progression, story, effects or more content. If an idea depends on something unknown (spawn patterns, a narrow balance window, feel, surprise), write it as `unknown`, not as a plus or a minus.

## 3. Cheap attacks

For each idea, check the stated rules against simple strategies: do nothing, repeat one action, mash, always take the safe move, always take the immediate reward, always hoard or always spend, fixed timing. A simple strategy that works is fine; a simple strategy that beats the intended state-reading play is a defect.

Agency check: for the key decision, name two situations where different actions are best for different reasons. If you cannot, mark the idea `weak: 선택이 무의미할 수 있음`.

Drop an idea only for a named hard defect: progress is unreachable, failure comes before any real decision, the rules contradict themselves, a simple strategy dominates, the actions are equivalent, or its value depends entirely on art or content beyond the budget. Never drop an idea because another one "sounds more fun".

## 4. Merge reskins

Strip the theme. Two ideas are the same game when four of these five match: state read, main state change, progress, risk coupling, what experts do differently. Keep one of them.

## 5. Mutate the promising ones

For a promising but weak idea, change one rule and say what behavior it should change:

- **invert coupling**: the action that makes progress also creates danger, or danger becomes the resource
- **delay consequence**: move a cost or reward into the future so short- and long-term choices differ
- **cash-out**: stored value counts only when committed under risk
- **information**: perfect → local, delayed or predictive; or acting reveals information
- **topology**: open space ↔ lanes, grid or graph; pool ↔ queue, stack or slots
- **commitment**: prepare then commit; choose before the outcome; recovering costs a future chance
- **hazard into tool**: the hazard can be redirected or exploited instead of only avoided
- **reduction**: remove a variable or a rescue action so the core action carries the game

Re-run the attacks and the merge on the new ideas. Stop when new ideas mostly repeat existing signatures, mutations add rules without new decisions, or the remaining questions can only be answered by playing.

## 6. Final options (now add theme)

Pick 2-3 options (3 for 넓게) with clearly different signatures. Only now give each a theme and fiction that fits its structure. Never copy another game's characters, names, art or exact systems; for each reference, say what you borrow and what you change.

Per option, same format:

| Item | Content |
|---|---|
| One-liner | what the player does and why it could be fun, one sentence |
| Structure | the signature in one line (e.g. 실시간 · 레인 · 가로채기 · 연쇄 · 위험이 보상을 만듦) |
| Key decision | the recurring choice and the state the player reads |
| Skill | what a good player does that mashing or waiting cannot |
| Target player | who, and which research finding they come from (if there is research) |
| Core loop | 30 seconds / 5 minutes / session |
| 목표 수치 (초안) | 2-4 timing targets with metric ids, e.g. `time_to_first_decision 5초 이내`, `run_length 60~120초`. The numbers card after G1 starts from these, before `first_build.md` exists |
| Conventions | follows: ... / breaks: ... (and the replacement), from the research list if there is one. At least one option breaks a convention marked `필수로 보임` or `흔함` |
| 플레이로 확인할 것 | 1-2 things the CEO will judge by playing the first build: "If ..., the player will ..." (only the CEO judges them) |
| Biggest unknown | the one question only playing can answer |
| First build | what the first build needs so the CEO can judge it by playing: the core loop, feedback on each action, losing and restarting |
| Risks | design, market and build risks |
| Build difficulty | low / medium / high, with the hardest part named |

Then a comparison table and your recommendation with reasons, based on structure, risk and build difficulty, never on predicted fun. The CEO decides.

`concept.md` starts with `## 한눈에` (at most 8 lines: one line per option and what the CEO decides at G1). Put the search record in `concept.md` under the appendix "탐색 기록": every root and mutated idea with its id, signature and one line on why it was dropped, merged or kept. It shows the CEO what was explored and lets later cards revisit dropped directions.

## Concept check (`[상세] 컨셉 점검`)

The CEO wrote an initial concept outside the studio, usually a One Page GDD, and wants to confirm it at G1. Do not make new options. Inputs: the `00_inbox/` files the card names (read-only, never edit them) and the research report if any. If it has a `웹 프로토타입 결과` section, what it says was confirmed counts as checked by play: mark those rows `확인됨 (프로토타입)` and spend the check on what was not tried.

1. Write `concept.md` from the CEO's document, keeping the CEO's words for the one-liner, core loop and pillars: `## 한눈에` (at most 8 lines), concept, design pillars (each with what it rejects; if the document has none, propose 3-5 marked `(제안)`), core loop (30 seconds / 5 minutes / session), controls, win and lose conditions, platform and session length, `목표 수치 (초안)`, what the CEO should check by playing, genre conventions kept or broken, risks, build difficulty, and one image brief (below).
2. Check it with the tools of steps 3 and 5 above (cheap attacks, the agency check, mutations only as fixes):
   - missing: any item of step 1 the document does not answer
   - structure: a simple strategy that beats state-reading play, a key decision without two situations where different actions win, a contradiction, unreachable progress
   - first build: decisions the first build cannot be made without (input, camera, how one run ends, failure)
   - scope: what looks beyond a small team's first build
3. For each problem, one concrete fix that keeps the CEO's core (a rule change, a cut, a default), numbered. If you think the concept cannot work, say so in one line with the named defect; never swap in your own concept.

Write the result in `concept.md` under `## 컨셉 점검`: `번호 | 항목 | 결과 (문제 없음 / 빠짐 / 위험) | 근거 | 보완 제안`. metadata adds `"check": {"missing": <n>, "risks": <n>}` and `"fixes": ["<번호> <한 줄>"]`.

## Image briefs

art-director turns your briefs into mockups and knows only what you write. One brief per final option, same format:

- Scene: which moment of play to show (e.g. the key decision just before the player commits)
- Screen: orientation and aspect ratio, camera angle
- Must include: player character, key objects, HUD elements and where they sit
- Mood: color, lighting, tone in general words (never name existing games, characters or studios)
- File name: `<option>_<subject>.png` (e.g. `a_main_screen.png`)

Save the briefs in the concept document under "이미지 브리프" and list them in metadata.

Method adapted from abagames/agentic-gamedev-skills (`exploring-game-design-space`, MIT License).
