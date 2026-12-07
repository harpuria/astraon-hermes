---
name: asset-review
description: Check generated images against the style guide and anchors before finishing any [에셋] card, and decide what to remake. Use before reporting every [에셋] card and on every style anchor candidate.
---

# Asset review

Review every image before you report the card. Remaking an image here is cheaper than a follow-up card later.

## How to look

If you can view images (`vision_analyze`), look at your images next to the anchor they should match. To save vision turns when reviewing 2 or more static assets of the same group (UI parts, icons, items, first-build batches), tile up to 4 into one preview image in the terminal (`ffmpeg` `hstack` or `xstack`/`tile` into `/tmp/<group>_preview.png`) and inspect the group in one `vision_analyze` call alongside the anchor; open an asset alone only when it looks suspect in the group preview. If you cannot view images, write `"visual_review": false` in the metadata and `시각 검수 미실시` in the summary's second line; then check only what the files and prompts can tell you.

## Checklist

- **File type first**: a raster image made by `image_generate` (PNG, JPG or WebP). An `.svg` file, or any image drawn with code or markup, fails at once: it is `재생성` with `image_generate`, never `승인` (SOUL, "No SVG, never").

**Style match**
- Proportions, outline, shading steps and light direction match the anchor.
- Colors stay in the `style_guide.md` palette; no new hues, no gradients unless the guide allows them.
- Same view and scale class as the rest of the set.

**Clean source**
- One subject, centered, with a margin; nothing touches the edge.
- Background is flat pure magenta (`#FF00FF`) or flat black for `blend: add` effects; no shadow, ground or texture.
- No magenta inside the subject.
- No text, letters, numbers, signatures or watermarks.

**AI artifacts** (the usual signs of AI-made art)
- Hands, fingers, eyes, limbs and faces: right count, right shape, no merging.
- Symmetric things (shields, faces, buildings) are symmetric.
- No meaningless micro-detail, noise or ornaments that the style does not have.
- Shapes make physical sense (straps attach, weapons have one handle).

**Frames** (any asset with frames, a `strip` or a `sheet`)
- Look at all frames of one state at once, never one by one: put them side by side in one preview image in the terminal, `ffmpeg -y -i <name>_%02d.png -filter_complex "tile=<N>x1" /tmp/<name>_preview.png` (for a sheet or strip, the image itself is the preview), and view that.
- Same size, outline and colors in every frame; feet on the same line.
- No two neighbouring frames show the same pose (a held frame makes the motion stutter), unless the card asked for a hold.
- Before writing `mirror: <direction>`, check that the still really faces the direction its name says; a sprite facing the wrong way is `재생성`, not mirrored.

**Readable in the game**
- The silhouette reads at the target size: the subject is recognizable from its outline alone.
- It stands out from the background colors it will sit on.

## Decide

Compare each image with the references its type uses (`style_guide.md`, "Approved references"), and for a main character with its identity row: an 불변 feature that changed is always a failure.

| 판정 | When | Action |
|---|---|---|
| 승인 | every checklist item passes | keep it, status `raw` (or `done` for ready PNGs) |
| 수정 | one or two items fail and the rest is right | remake with the problem named in the prompt ("five fingers", "no text"), passing the failed image as the source if the model can edit |
| 재생성 | the style, the identity or the composition is wrong | remake from the references with a changed prompt |

At most 3 tries per asset (the first and 2 remakes), inside the card's call limit. Still failing, or no calls left: keep the best as `draft` and name the problem in `asset_list.md`. Never give a numeric score; name what differs and how to fix it.

Append one line per asset to `02_design/assets/review_log.md`: `날짜 | 카드 | 에셋 | 시도 | 판정 | 다른 점 → 수정 지시`.

Add `"review": {"approved": 0, "revised": 0, "regenerated": 0, "draft": 0}` to the metadata.
