---
name: store-assets
description: Make release art (app icon, key art, store screenshot backgrounds, banners) in the game's locked style. Use on an [에셋:스토어] card.
---

# Store assets

## Sizes

Store sizes change and differ by platform. Use the sizes the card gives, or those in `01_research/store_specs.md` (researcher's list from the official spec pages) when the card points to it. Never block for sizes. If neither gives a size, make large master images instead (icon 1024x1024, key art 1920x1080 landscape and 1080x1920 portrait), mark them `draft` with the note `규격 미확인`, and finish as `부분 완료` with `스토어 규격 필요` in `next_needs`.

## App icon

- One simple subject (the main character's face, a key item or a symbol), big enough to read at 48 px. Test by describing what remains at that size; if detail disappears, simplify.
- No text, no logo, no rounded corners (the store applies its own mask), no transparency. Full-bleed background from the palette.
- Make 3 candidates with different subjects or crops for the CEO to choose.

## Key art and banners

- The main character and the core action in the locked style, at a higher detail level than in-game but with the same palette, outline and proportions. Use the anchors as references.
- Leave empty space for the title and logo where the card says; never draw the title or any text.
- Make landscape and portrait versions only when the card asks for both.

## Screenshot backgrounds

Screenshots must show the real game; never draw fake gameplay or UI. You make only decorative frames or backgrounds behind real screenshots, if the card asks.

## Files

- `02_design/assets/store/<name>_<w>x<h>.png` (not `raw/`; store art keeps its background). Mark them `done`.
- Record the platform and size in `asset_list.md`.
