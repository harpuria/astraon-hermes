---
name: asset-pipeline
description: Turn art-director's raw images into game-ready assets with a repeatable script, using asset_list.md and its notes. Use on the first [빌드] card (the first-build assets), on a [빌드:에셋 반영] card, or a card that asks to bring in or update the art-director's assets.
---

# Asset pipeline

## Rules

- Never modify `02_design/`. Read `asset_list.md`, `style_guide.md`, `anchor/` and `raw/` from there; write only inside the game folder (`04_build/game/`).
- `done` files: copy into the game's asset folder unchanged.
- `raw` files: process with a script in the game folder, `tools/process_assets.*`, with project-local dependencies only (a Python virtual environment in the repository with Pillow, or Node with a local `sharp`). No global installs.
- The script must be re-runnable: running it again on the same inputs gives the same outputs, so new raw files can be added later. If a `raw` row's source file in `02_design/assets/game/raw/` is missing (e.g. cloned on another Mac, since `raw/` is gitignored) **and** its processed output file already exists in `04_build/game/`, keep the existing processed file and skip it instead of failing or replacing it with a placeholder.
- `draft` or missing assets (with no processed file in `04_build/game/` either): keep placeholders and list them in the report.

## Processing steps per raw file

1. **Background**: key out magenta `#FF00FF` with a soft matte, not a hard cut: pixels near the key become partly transparent by their distance from it, and the magenta tint is removed from the edge pixels that remain (despill). A hard key leaves pink rims and jagged edges. Pixel-art assets (`style_guide.md`) use a hard key instead, so edges stay crisp. Exception: `blend: add` files keep their black background; import them with additive blending.
2. **Sheet**: `strip: N` → cut into N equal frames from left to right; `sheet: RxC, cell WxH` → cut by that grid. Before cutting, check that no visible pixel crosses a cell line (a part crossing means the sheet is rejected, never 'fixed' by keeping the largest piece).
3. **Trim**: crop to the visible pixels plus a small even margin. Frames of one animation share one crop box so they do not jitter.
4. **Scale** to the target size in `asset_list.md`: nearest-neighbour for pixel art, smooth resampling otherwise (`style_guide.md` says which). Keep the aspect ratio.
5. **Palette**: if `style_guide.md` lists hex colors, snap each pixel to the nearest palette color (pixel art especially).
6. **Baseline**: characters and props stand on the same bottom line: align the lowest visible pixel to the same offset in every frame.
7. **Notes**:
   - `slice: Npx` → set 9-slice borders in the engine's import or UI settings.
   - `pivot` → set the sprite origin.
   - `mirror: west` → do not create a file; flip the east sprite in code.
   - `breathe` → no idle frames: animate the base sprite in code with a slow scale loop (about 2% taller and 2% narrower and back, 1-1.5 s, origin at the feet so the feet do not move). For pixel art, step it in whole pixels.
   - `recolor: <source>, <old hex> → <new hex>, ...` → create the variant file from the processed source by exact color replacement (only the listed colors, no tolerance, alpha kept), saved under this row's name; or swap the colors in the engine if it has a palette or tint option that keeps the other colors.
   - `tile: x|y|xy` → check the seam; if it shows, blend or mirror the edges.
   - `dir: right` → the sprite points right; rotate in code.
8. Save to the game's asset folder with the same file name.
9. **Hard checks** (by the script, on every processed file): the file is a raster image (PNG, JPG or WebP); an `.svg` or any vector or markup file from `02_design/assets/` is rejected with the reason `SVG는 쓰지 않음 — 이미지 생성으로 다시` and never converted or used; the subject does not touch the raw image's edge (cut off); after background removal the image has real transparent pixels and the subject covers between 5% and 95% of the canvas; almost no magenta pixels remain; the size and aspect match the target in `asset_list.md`; a `strip` or `sheet` gives the listed number of frames of equal size; in one action, the subject's height varies by less than about 5% between frames and the lowest visible pixel (the feet) sits on the same line within 2 pixels. A file that fails keeps its placeholder in the game. Write `qa/asset_report.md` (`에셋 | 검사 | 결과 | 이유`) and list failures in metadata `asset_rejects`: `[{"name": "<asset>", "reason": "<쉬운 말 한 줄>"}]`.

## Sound

On a `[빌드:사운드 반영]` card. The files are in `02_design/audio/inbox/<id>.<wav|mp3>`: effects and ambiences made by sound-director with ElevenLabs (상태 `생성됨`), music and voice made by the CEO (상태 `받음`). Take only the ids the card lists, or every id with a file whose 상태 is not `반영됨`; `sound_list.md` gives each id's use, length and whether it loops. You cannot hear; check by measurement.

- Process with `tools/process_sounds` (ffmpeg, re-runnable, writes into the game's audio folder, never changes the inbox):
  1. Trim leading silence; for effects also trim the trailing silence after a short fade (about 20 ms).
  2. Loudness: normalize with `loudnorm` to about -16 LUFS for music and ambience, about -14 LUFS for effects (true peak -1 dB); voice like effects.
  3. Loops: cut to the length in the list and add a very short crossfade at the seam if needed; note the loop point.
  4. Format: web builds `.mp3` (and `.ogg` if the template loads both); Godot `.ogg` for music and ambience, `.wav` for short effects.
- Check each file and write `qa/sound_report.md` (`id | 길이 | LUFS | 피크 | 판정 | 메모`): too long or too short against the list, clipping (peak at 0 dB), silence only, loudness far off after normalizing, or a loop seam with a level jump. A failed file gets `다시` with the reason in plain Korean ("루프 이음매에서 소리가 튐", "3초 목표인데 12초").
- Wire each id to its "effect sound slot" from the game feel work; replace the placeholder beep. Volumes for music and effects live in the data or tuning overrides.
- An id with no file yet keeps its placeholder; list it in `not_verified`.
- metadata adds `"sounds": {"반영됨": [...], "다시": [{"id": "...", "reason": "..."}], "없음": [...]}` and `"sound_report": "<absolute path>"`; log `[에셋] 사운드 N개 반영` in `DEVLOG.md`.

## Contact sheet

Write `contact_sheet.png` in the repository: the new assets at game size next to the `anchor/` images, on a neutral gray background. List its path in metadata `artifacts` (the Producer attaches it) so the CEO can check consistency at a glance, and log `[에셋]` in `DEVLOG.md`.

## Engine settings

- Pixel art: nearest-neighbour filtering, integer scaling, no mipmaps.
- Additive effects: additive blend mode on the sprite or material.

## Report

Summary: processed, copied and placeholder counts. metadata adds `"placeholders": [...]` and `"contact_sheet": "<absolute path>"`.
