---
name: encounter-design
description: Turn the designer's segment intents into concrete content the game loads - waves, levels, spawn tables, obstacle and enemy patterns - in encounters.csv, with a difficulty curve checked by hand. Use on the first-build numbers card and on any card that adds or changes levels, waves, enemies or patterns.
---

# Encounter design

Rules say what can happen and balance values say how strong; encounters say what actually appears, in what order, and why. If nobody writes this, engineer invents it while coding and the game's pacing is an accident. You own `02_design/systems/encounters.csv`; engineer loads it as data and never hard-codes content.

Not every game has encounters. For a game with no waves, levels or patterns (a pure puzzle with hand-made boards belongs here; a toy with no challenge does not), write one line in `rules.md` saying why the table is not needed and skip it.

## Inputs

- `구간 의도` in `first_build.md` (segment names, lengths, intent). On the first numbers card, which runs beside the scope card, it may not exist yet: derive 3-4 segments from the chosen option's core loop and `목표 수치 (초안)` in `concept.md` (intro → mix → twist), mark them `가설`, and list `구간 의도 확인 필요` in `next_needs`.
- `콘텐츠 목록` (which enemies, obstacles and items exist) and `rules.md`.
- `목표 수치`: `first_fail`, `run_length` and the others are the constraints the curve must meet.

## `encounters.csv`

One row per thing that appears or per pattern step. Default columns (add game-specific ones at the end, in English):

`id, segment, order, trigger, content_id, count, params, difficulty, intent`

- `segment`: the designer's segment name (`intro`, `mix`, `twist`).
- `order` / `trigger`: when it appears: a time (`t>=15`), a count (`after 5 cleared`), a score, or `random(weight=3)` for procedural play.
- `content_id`: an id from the `콘텐츠 목록`; never a new enemy or item the design does not have (propose it in `next_needs`).
- `params`: speed, gap, hp and the like as `key=value;key=value`, each pointing to a balance id where one exists (`speed=enemy_speed_base*1.2`).
- `difficulty`: your 1-10 estimate, so the curve can be read down the column.
- `intent`: one of `가르치기` (one new thing, hard to fail), `시험하기` (the player must use what was taught), `비틀기` (a known element behaves differently or combines), `쉬어가기` (a breath after a peak), plus a few words.

## How to build the curve

1. **One new thing at a time.** Introduce each element alone and safely before combining it. Never teach and test in the same row.
2. **Teach → test → twist.** Each element goes through the three; a twist reuses known elements instead of adding content.
3. **Sawtooth, not a ramp.** Difficulty rises inside a segment and drops at the start of the next; put a `쉬어가기` after each peak. A straight ramp reads as a wall.
4. **Meet the targets.** Place the first real threat so that a new player's first failure lands inside `first_fail`, and size the segments so a run fits `run_length`. Show the arithmetic in `rules.md` (time per row, cumulative time, where the expected first failure falls).
5. **Decisions, not reflex walls.** Each `시험하기` row should offer two workable answers with different costs. If only one answer exists, it tests execution, not choice; say so in `intent`.
6. **Procedural play**: give ranges and weights per segment instead of fixed rows, and the rule that prevents unfair combinations (e.g. never two unavoidable hazards within the reaction window). Name the reaction window as a balance id.
7. **Budget**: the first build needs 60-120 seconds of authored or parameterized content, not a campaign. Stop there.

## Check by hand

In `rules.md`: a short table of the run (segment, time span, peak difficulty, new element), the expected time of first failure against `first_fail`, and one walkthrough of a `시험하기` row naming its two answers. Mark anything that depends on feel or reaction time as `가설`; the play log and the engineer's simple-strategy check will test it.

## Report

metadata adds `"segments": [...]`, `"encounter_rows": <n>` and `"unverified": [...]`.
