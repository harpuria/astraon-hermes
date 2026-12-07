---
name: style-setup
description: Write a game's art style guide and make its anchor images. Use on an [에셋:스타일] card (before G1 on the concept check path, right after G1 on the options path), or when a card says the CEO approved a style change.
---

# Style setup

The style guide and the anchors are what keep every later asset consistent. Each asset card copies the style paragraph and passes the anchors as references, so vague words here turn into drift in every image later.

## Inputs

The concept document and its design pillars, and the mockup in `02_design/assets/concept/`: on the concept check path (before G1) the checked `concept.md` and its one mockup; on the options path the option and mockup the CEO picked at G1.

## 1. Write `02_design/assets/style_guide.md`

Fill every field with a concrete value, never an adjective alone:

| Field | Example |
|---|---|
| Art style | pixel art, hand-drawn, flat vector, painterly |
| Base size | main character 32×32 px; tile 16×16 px |
| Proportions | 2.5 heads tall; head 40% of height |
| Palette | 12-24 hex codes, grouped (skin, outline, UI, accents) |
| Outline | 1 px, `#1a1022`, on characters and items only |
| Shading | 2 shading steps, hard edges, no gradients |
| Light | from the top left |
| View | side view, 3/4 top-down, or front |
| Directions | 1, 4 (S, N, E; W mirrored) or 8 |
| Backgrounds vs. characters | backgrounds lower saturation and contrast, no outline |
| Avoid | photorealism, gradients, text, glow except effects, extra detail below the base size |
| Character identity (each main character) | 불변: hair color, outfit colors, a scar, the hat; 허용: pose, expression, held item |

## 2. Write the fixed style paragraph

One paragraph in English that goes into every asset prompt word for word. Use only words an image model can act on: medium, size class, line, shading steps, palette, light, view, proportions, background, and an "avoid" list. No mood words alone ("cozy", "epic"), no names of games, artists or studios.

Template:

```
<art style> game asset, <view>, <proportions>. <outline>. <shading>, light from <direction>.
Limited palette: <hex codes>. Single subject, centered, flat pure magenta (#FF00FF) background,
no shadow, no ground. Avoid: <avoid list>.
```

Add two tables at the end of `style_guide.md`:

```markdown
## Approved references
| id | 파일 | 쓰는 곳 | 승인 |
|---|---|---|---|
| style-01 | anchor/hero.png | 모든 유형 (스타일), 주인공 | <날짜> 앵커 확정 |

## Generation profiles
| 유형 | 모델 | 비율 | 참조 |
|---|---|---|---|
| 캐릭터 | <image_gen.model> | square | style-01 |
| 아이템 | <image_gen.model> | square | style-01 |
| UI | <image_gen.model> | square | style-01 |
| 배경 | <image_gen.model> | landscape | style-01 |
| 이펙트 | <image_gen.model> | square | style-01 |
```

Fill the model from your configured `image_generate` model. The tables are the only part of a locked guide you may change, and only by the steps in "Type references" and "Changing the model" below.

## 3. Make the anchors

- Make the main character (idle, facing the viewer or the game's main direction) and 1-2 key props or items with the style paragraph.
- Make 2-3 candidates of each, save them in `02_design/assets/game/anchor/` as `<name>_v1.png`, `<name>_v2.png` and so on.
- Follow the `asset-review` skill on every candidate. Drop candidates that fail before showing them.
- Record each prompt and reference in `assets/prompts.md`.

## 4. Style approval

The Producer shows the guide and the anchors (in the G1 confirm on the concept check path). The first build's art waits for this pick, so keep the candidates few and clearly different. After the CEO approves, the next asset card renames the chosen anchors without the version suffix (`hero.png`) and moves the others to `anchor/rejected/`, both with Move File. From then on `style_guide.md` and `anchor/` are locked.

## Type references

The first approved asset of each type (UI, background, item, effect) becomes that type's reference, so later assets of the type match it and not only the anchors. `first-build-assets` proposes one candidate per type; the Producer asks the CEO with the first `플레이 가능`. When `06_decisions.md` has `유형 기준 확정: <files>`, add a row per file to "Approved references" and the id to that type's profile. Never move, rename or overwrite a reference file.

## Changing the model

Only when the card says the CEO approved a model change. Remake 3 approved assets of different types with the new model and the same prompts and references, put old and new side by side in `02_design/assets/model_check_<date>.png` if you can, or list them, and report which looked closer to the references. Update the profiles only after the CEO confirms.

## Changing a locked style

Only when the card says the CEO approved it. Change the guide, make new anchors, and list in the summary which existing assets must be remade.

## Report

metadata adds `"style_guide": "<absolute path>"` and `"anchors": [...]`.
