---
name: vfx-assets
description: Make visual effects (spells, projectiles, hits, pickups, level-up) as frames or single sprites. Use on an [에셋:이펙트] card.
---

# VFX assets

## Pick the background by how the effect is drawn

| Effect | Background | Notes value |
|---|---|---|
| Glowing, soft or semi-transparent (fire, magic, light, sparks, smoke glow) | flat pure black `#000000` | `blend: add` — the engine draws it with additive blending, so black disappears; no background removal |
| Solid-shaped, hard-edged (rock shards, slash arcs, coins, cartoon puffs) | flat pure magenta `#FF00FF` | `blend: normal` — engineer removes the magenta like other assets |

Never put glowing effects on magenta: soft edges mix with magenta and leave a pink fringe.

## Making effects

- Describe shape and motion in plain terms: "circular burst", "spiral", "trail toward the right", "expanding ring".
- Use palette colors from `style_guide.md`; effects may be brighter than characters but keep the palette's hues. If the design has effect types (elements, teams, damage kinds), give each one color family and keep it in every effect of that type.
- Size relative to the base size class (e.g. "hit spark about half the character's height").
- Frames: first try one image with all frames in a horizontal row (equal spacing, same scale, the effect growing then fading). Write `strip: N`. If the frames do not progress cleanly, make 3 key frames (start, peak, fade) as separate images; the engine can scale and fade between them.
- A projectile is one sprite pointing right (`dir: right`); the engine rotates it.
- Mark the center or origin in the notes when it is not the image center (`pivot: bottom` for an effect rising from the ground).

## Files

- `raw/vfx/<name>_<frame or strip>.png` (`fireball_strip.png`, `hit_spark_01.png`).
- `asset_list.md` notes: `blend`, `strip`, frames, fps, `pivot`, `dir`.
