---
name: character-assets
description: Make character, enemy and NPC sprites (base pose, directions, states, animation frames) that match the anchors. Use on an [에셋:캐릭터] card.
---

# Character assets

## Order of work

1. **Base image first.** For each character, make one idle image in the main direction, with the style paragraph and the main character anchor as references. Review it (`asset-review`) before anything else; every other image of this character uses it as a reference.
2. **Directions.** Make each extra direction with the base image and the anchor as references. Do not generate mirrored directions: make east and write `mirror: west` in the notes; the engine flips it.
3. **States.** Make one key pose per state the card lists (for example idle, move, act, hit), with the base image as a reference.
4. **Animation frames**, only if the card asks for frames:
   - First try one image holding all frames of a state as a sheet on a fixed grid (sheet rules below). Write `sheet: <rows>x<cols>, cell <W>x<H>` in the notes (a single row may still be written `strip: N`); engineer slices it by the grid.
   - If the frames differ in size or design, fall back to one frame per image with the base image as a reference.
   - Keep frame counts small (2-4 for idle and move). If frames still do not match, mark them `draft` and say which.
   - **Idle needs no frames.** Unless the card asks for drawn idle frames, write `breathe` in the base image's notes and generate none: engineer animates the base image with a small deterministic squash and stretch (feet fixed). Draw idle frames only for a character whose idle must move a part (a tail, a cape, a flame).
5. **Color variants are not drawn.** An enemy or NPC that differs from another only in color (a red slime and a blue slime, an elite version) gets no image of its own: write one row with `recolor: <source asset>, <old hex> → <new hex>, ...` (colors from `style_guide.md`'s palette, at most 4 swaps) and engineer swaps the colors. Draw a new image only when the shape changes.

## Identity recap

Write a short `정체성 요약` for each character once its base image is approved, from `style_guide.md`'s 불변 list: 4-6 fixed features in English (silhouette, head-to-body ratio, the main colors with hex, the one signature item, outline). Store it in `asset_list.md` with the character, and paste it word for word into every later prompt for that character (directions, states, frames, remakes), together with the base image as reference. Never shorten or rephrase it per prompt: drift starts where the wording changes.

## Sheet rules (frames on one image)

- Flat `#FF00FF` background over the whole image, no floor, shadow, gradient or border lines.
- A fixed grid: say rows, columns and the cell size in the prompt ("a 1x6 sprite sheet, each cell 256x256"), and that every frame is the same character at the same scale.
- Each frame stays inside its own cell with an empty margin of about a tenth of the cell on every side; nothing crosses a cell line (a sword tip or an effect that crosses goes in its own FX sheet).
- Feet on the same line in every cell, at the same height from the cell bottom; the body never grows or shrinks between frames of one action.
- One action per sheet. Effects (slashes, dust, sparks) are a separate FX sheet, not drawn on the character.
- If a sheet breaks these rules, mark it `draft` with the broken rule; engineer's checks will also report it.

## Consistency

- Same scale, view and outline as the anchor. Every character of one game fits the base size class in `style_guide.md`; a bigger enemy is a stated multiple (e.g. 2× base size).
- Feet on the same baseline in every image: subject standing at the same height in the frame, with the same margin below.
- Never use your latest output as the reference for the next character; always the approved anchor plus that character's own base image.

## Files

- `raw/characters/<name>_<state>_<direction>.png` for the player and NPCs, `raw/enemies/...` for enemies; frames add `_<frame number>` (`hero_walk_east_01.png`) or `_strip` for a strip.
- One row per state and direction in `asset_list.md`; notes hold `mirror`, `strip`, `breathe`, `recolor`, frames and fps.
