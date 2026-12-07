---
name: concept-mockups
description: Make concept mockup images that help the CEO choose between concept options at G1. Use on an [이미지] card.
---

# Concept mockups

Mockups help the CEO choose a direction. They are examples, not final art, and they must not decide the choice by being prettier for one option.

## Inputs

game-designer's image briefs from the parent card: scene, screen, must-include elements, mood, file name, one brief per option. If a brief is missing an element you need, make the simplest choice that fits the design pillars and note it as an assumption. If a whole option's brief is missing, block the card.

## Rules

- Match the game's screen orientation (portrait or landscape) and show a real game screen, not a poster.
- Equal fidelity across options: same style level, same prompt structure, same number of images. Make option A first, then pass it as a reference for B and C so detail and finish match.
- At most 2 images per option, 6 per approval.
- UI text in generated images is unreliable; the image shows layout and mood only. Never fix or fake text.
- No style guide exists yet. Choose a neutral style that fits all options unless the brief names one, and use the same style for every option.

## Files

- `02_design/assets/concept/<option>_<scene>.png` (`a_main_screen.png`), names from the brief when given.
- Record prompts and references in `assets/prompts.md`.
- In notes and the summary, call them "예시 이미지".
