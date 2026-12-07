---
name: environment-assets
description: Make backgrounds (one image or scrolling layers) and tiles or terrain pieces that sit behind characters. Use on an [에셋:배경] card.
---

# Environment assets

## Backgrounds

- A fixed screen needs one background image. Make separate layers only when the game scrolls: `far` (sky, distant shapes), `mid`, `near`. The far layer fills the whole image with no transparency; mid and near layers sit on magenta so engineer can cut them out.
- Use the screen orientation and aspect ratio of the game. Ask for a wide image for horizontal scrolling.
- Keep backgrounds quieter than characters: lower saturation and contrast, fewer details, no outline unless `style_guide.md` says so. Characters and effects must stay readable on top. Leave the area where the action happens plain.
- Repeating layers: ask for "seamless horizontally, left and right edges continue each other" and write `tile: x` in the notes. Image models often miss this; engineer checks the seam and mirrors or blends it if needed.

## Tiles and terrain

- Image models cannot reliably keep an exact tile grid. Make one ground texture per terrain type ("seamless repeating texture, top-down, no objects") and write `tile: xy`; engineer cuts it to the tile size.
- Make edges, corners and transitions as separate images on magenta only when the card asks for them; list what each one connects.
- If the card needs a full tileset with exact grid pieces, deliver the textures and pieces you can make and list the missing pieces in the summary.

## Props in the scene

Trees, rocks and buildings that characters stand in front of follow the item rules for framing (one subject, magenta background, ground line at the bottom of the subject) and go in `raw/backgrounds/props/`.

## Files

- `raw/backgrounds/<scene>_<far|mid|near>.png`, `raw/tiles/<terrain>.png`, `raw/tiles/<terrain>_<edge>.png`.
- `asset_list.md` notes: `layer`, `tile: x|y|xy`, target size.
