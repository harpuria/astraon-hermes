---
name: economy-balance
description: Balance resources, rewards and sinks in any genre (currencies, items, points, energy) and check the usual failures by hand. Use on [상세] systems cards that add or change resources, rewards, shops or upgrades.
---

# Economy balance

This skill is a toolbox and a list of failures common to most games. It never decides which resources the game has; the chosen concept and the GDD decide that. Use only the parts the design needs, and add a resource only when the design asks for it.

## Sources and sinks

- Draw a table of every resource the design has (currency, items, points, energy, lives, time): where it comes from (sources), where it goes (sinks), and the rough rate of each per minute or per session.
- Every resource needs at least one sink the player wants. A resource with no meaningful sink piles up and stops mattering.
- A new resource is justified only when it creates a new decision. Each extra one is something the player must learn.

## Rewards

- Write what each reward is for: progress, a choice, a surprise, or a reason to return. A reward that serves none of these is noise.
- Random rewards: give the probability and the expected value per attempt, and the worst realistic streak (e.g. chance of no rare item in 20 tries). Write the intent next to it.
- Rewards and costs are designed together with `progression-math`: time to afford the next thing is the pacing.

## Number ranges

- Give every value a range in the CSV (`min~max`) and say what happens at the limits (cap, wrap, error).
- Check the largest value the design can reach. Whole numbers beyond about 9e15 lose precision in ordinary doubles, and values beyond about 1.8e308 overflow. If the design can get there, write `큰 수 처리 필요` in `next_needs` so engineer plans for it.
- Decide the display rule for large values (separators, K/M suffixes, decimals) in `rules.md`.

## Failures to check

| Failure | Sign in your numbers |
|---|---|
| Inflation | income grows faster than every sink; prices stop mattering |
| Dead resource | a resource with no sink the player wants, or one that is never short |
| Dominant choice | one option is better than all others at every point, so there is no decision |
| Meaningless early upgrades | a later multiplier makes the first upgrades less than about 1% of the effect |
| Wall | waiting or grinding time jumps more than about 3× between neighboring steps with nothing new to do |
| Unwinnable shortage | a required resource can run out with no way to recover |

For each failure, write in `rules.md` whether it applies and how your numbers avoid it.

## Report

metadata adds `"resources": [...]` (each with its sources and sinks) and `"failures_checked": [...]`.
