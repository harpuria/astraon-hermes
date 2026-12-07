---
name: first-build-assets
description: Make the art and UI parts the first build needs, from the approved anchors, in priority order within one card. Use on the [에셋:첫 빌드] card.
---

# First-build assets

The studio makes no prototype: the CEO's first play is the first build, and it should already look like the game. This card makes what that build shows. Engineer starts the build when this card finishes and keeps placeholders only for what is missing, so finishing on time matters more than finishing everything.

## Before you start

1. Read `06_decisions.md`. If it has no `앵커 확정` line, the CEO has not picked the anchors yet: block the card with `kind: dependency` and `needs: CEO 앵커 선택`. Make nothing.
2. Lock the style (the `style-setup` skill, "Style approval"): rename the chosen anchors without the version suffix and move the others to `anchor/rejected/`, with Move File. If an earlier card already did, skip this.

## Inputs

- `style_guide.md` (the fixed style paragraph) and the approved files in `anchor/`.
- The `콘텐츠 목록` in `first_build.md`: every row that is not a sound.
- The parts list in `02_design/ui/ui_flow.md` (buttons, panels, bars, icons and their approximate size).

## Order and budget

The 20-call limit covers the whole card. Make the groups in this order and load each group's skill for its rules before you start that group:

| Order | Group | Skill |
|---|---|---|
| 1 | Main character, only the states and directions the first build uses | `character-assets` |
| 2 | Key objects: enemies, obstacles, items the core loop needs | `character-assets` or `item-assets` |
| 3 | UI parts from `ui_flow.md` | `ui-assets` |
| 4 | One background (or the tiles the first screen needs) | `environment-assets` |
| 5 | The rest of the `콘텐츠 목록` | by kind |
| 6 | Effects, only if calls remain | `vfx-assets` |

One try per asset first; spend retries only on groups 1-3. A weak result stays as `draft` rather than eating the calls the next group needs.

## Finish

- Run `asset-review` on what you made. Keep `asset_list.md` current; add a row with status `todo` for every listed asset you did not get to.
- `완료` when groups 1-4 are `raw` or `done`; otherwise `부분 완료`. Never block for quality or for running out of calls.
- metadata adds `"made": [...]`, `"draft": [...]`, `"remaining": ["<asset> — <group>"]`, so the Producer can create the follow-up `[에셋:<용도>]` cards, and `"type_reference_candidates": {"UI": "<file>", "배경": "<file>", "아이템": "<file>"}` (one approved asset per type, the one that best matches the anchors).
