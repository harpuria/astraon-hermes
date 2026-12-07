---
name: ui-assets
description: Make UI image parts (buttons, panels, bars, frames, icons) that the engine assembles. Use on an [에셋:UI] card.
---

# UI assets

UI art is a set of parts, not a screen. Layout, text, numbers, animation and fonts are engineer's job in the engine; you deliver the image pieces.

Inputs: the parts list in `02_design/ui/ui_flow.md` (which buttons, panels, bars and icons each screen uses, and their approximate size). Make only the parts it lists, plus what the card adds.

## Rules

- **No text in any image.** No letters, numbers or labels on buttons, tabs or banners. The engine draws text with a font. Image models misspell text, and baked text cannot be translated or changed.
- **Stretchable frames (9-slice)** for buttons, panels, dialog boxes and bars: plain center, decoration only in the corners and along the edges, borders of even thickness on all four sides. Make them square or near-square at a generous size. Write the estimated border thickness at the target size in the notes (`slice: 12px`); engineer checks and adjusts it.
- **States:** make the normal state, then the pressed state with the normal image as a reference (same size and outline, darker or inset). Leave disabled and hover to the engine (desaturate or tint) unless the card asks for them.
- **Bars** (HP, progress): one frame and one fill as separate images; the fill is a plain horizontal strip the engine crops.
- **Icons:** one subject per image, same framing for the whole set (subject fills about 80% of the frame, same view, same outline and light). Make the set in one card so they match. Icons sit on the same magenta background; a frame or rarity border is a separate UI part, not baked into each icon.
- Match `style_guide.md`: palette, outline and light. UI may use the UI colors of the palette but no colors outside it.
- Never draw a full screen mockup here; that is a concept mockup (`[이미지]`).

## Files

- `raw/ui/<part>_<state>.png` (`button_primary_normal.png`, `panel_dialog.png`, `bar_hp_fill.png`), icons `raw/ui/icons/icon_<name>.png`.
- `asset_list.md` notes: `slice`, `fill` for bar fills, `icon set: <name>` for icons.
