---
name: item-assets
description: Make items, equipment, currencies and pickups for the game world and the inventory. Use on an [에셋:아이템] card.
---

# Item assets

## Two uses, one source

An item often appears in two places: in the world (small, at the game's base size class) and as an inventory or shop icon (larger, more detail visible). Make one source image per item; write both target sizes in `asset_list.md`. Make a separate world version only when the card asks for it.

## Rules

- One item per image, same view and angle for the whole set (3/4 view facing left is a common default; follow `style_guide.md`), same light and outline.
- The item fills about 80% of the frame, centered, on flat magenta.
- Make all items of one card in the same prompt structure; change only the item description.
- Rarity (only if the design has it): do not bake rarity frames or glows into items. Rarity is a UI part (`ui-assets`) or an engine tint. If the design wants rarity in the item itself, use a color rule from the palette (e.g. common gray metal, rare blue gem, epic purple gem) and write it into `style_guide.md` once.
- Currencies, if any, get a small stack or pile version only when the card asks for it.
- Upgrade tiers (only if the design has them, e.g. sword +1, +2, +3): make tier 1, then each next tier with the previous one as a reference, adding detail rather than changing the shape.

## Files

- `raw/items/<category>_<name>.png` (`weapon_fire_staff.png`, `currency_gold.png`), tiers `_t1`, `_t2`.
- `asset_list.md`: target sizes for world and icon, tier, rarity color if any.
