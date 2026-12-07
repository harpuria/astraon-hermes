---
name: progression-math
description: Design progression and cost curves from target play times, and check them by hand. Use on cards that set levels, upgrade costs, experience, difficulty or pacing.
---

# Progression math

## Start from time, not from numbers

1. Write the target times first: e.g. first upgrade in 10 s, first new feature in 3 min, first new area or mode in 30 min, a session of 10 min. Take them from `목표 수치` in `first_build.md` (same metric ids); on the first numbers card, which runs before `first_build.md` exists, take the chosen option's `목표 수치 (초안)` in `concept.md`; then the GDD or the card; if missing, propose them as `가설`. When a play log summary exists, compare its measured times with your targets and say where they differ.
2. Time to the next step = cost of the step ÷ income (or progress) per second. Choose curves so this time follows the targets.
3. Only then pick formulas and constants.

## Curve shapes

| Shape | Formula | Use |
|---|---|---|
| Linear | `a + b·n` | early steps, small ranges |
| Polynomial | `a·n^k` (k 1.5-3) | steady growth that stays readable |
| Exponential | `base·r^n` (r slightly above 1) | costs that must outrun income; long-term growth |
| Soft cap | `max·n/(n+h)` | stats that should approach a limit |
| Steps | flat with jumps at milestones | unlocks, tiers |

- Cost and income must be designed together. If cost grows as `r^n` and income grows slower, waiting time grows; that is the pacing knob.
- Avoid walls: where waiting time jumps more than about 3× between neighboring steps, add an unlock, a multiplier or a new source.
- Give every constant an id in the CSV and an intent ("r = 1.15: each level waits about 15% longer").

## Check by hand

You cannot run code. In `rules.md`, write a small table computed by hand for sample steps (e.g. levels 1, 5, 10, 25, 50, 100): cost, income, waiting time, total time so far. Show the arithmetic for one row. Compare total time with the targets.

If you need more than about 10 sample points, a random element or a player model, write `시뮬레이션 필요` with what to simulate in `next_needs`; the Producer gives engineer a card.

## Report

metadata adds `"targets": [...]` (target times) and `"checked_points": [...]` (the sample rows you computed).
