---
name: ui-wireframe
description: Plan the game's screens before the first build - a UI flow document and plain HTML wireframes engineer builds from. Use on the [상세] 첫 빌드 범위 card (ui_flow.md), on the [상세] 와이어프레임·GDD card (wireframes.html), and on a [상세] card that adds or changes screens.
---

# UI wireframe

UI is cheap to plan and costly to move once built. Before the first build, write which screens exist, how the player moves between them, and where each element sits. Engineer builds from this; art-director makes UI parts from its list; the CEO compares it with the first build.

Plan only the screens the first build needs (from `first_build.md`). Add screens later on the card that adds the feature.

## Inputs

- `concept.md` (pillars), `first_build.md`, your `gdd.md` sections on controls and the core loop.
- The platform, orientation and aspect ratio from `00_project.md` and the card.
- The G1 mockup of the chosen option (`02_design/assets/concept/`): it shows mood and HUD placement, not exact layout.

## `02_design/ui/ui_flow.md`

```markdown
# UI 흐름
- 화면 비율: 16:9 가로 (기준 해상도 1280x720) / 안전 영역: 휴대폰 노치·하단 바
- 글자 크기 단계: 큰 제목 / 버튼 / 본문 / 작은 정보 (4단계만)

## 화면 목록
| id | 이름 | 언제 나오나 | 나가는 곳 |
|---|---|---|---|
| title | 시작 화면 | 실행 시 | play (시작), settings |
| play | 플레이 | 시작 누름 | pause, result |
| result | 결과 | 패배 또는 클리어 | play (다시 하기), title |

## play
| 요소 | 위치(붙는 곳) | 크기 | 내용·동작 | 문구 id | UI 부품 |
|---|---|---|---|---|---|
| 점수 | 위 가운데, 안전 영역 안 | 큰 제목 | 점수 숫자 | 없음 (숫자) | 없음 (글자) |
| 안내 한 줄 | 아래 가운데, 화면 폭 80% | 본문 | "탭해서 점프" (임시) | tut_play_jump | 없음 (글자) |
| 일시정지 버튼 | 오른쪽 위 | 손가락 크기 | pause로 이동 | 없음 (아이콘) | button_icon |
```

Rules:

- Use screen ids in English (`title`, `play`, `result`); engineer names screens the same way.
- Place elements by edges and anchors ("오른쪽 위, 안전 영역 안", "아래 가운데, 화면 폭 80%"), never pixel coordinates. Sizes by the text-size steps or "손가락 크기" for touch buttons.
- Every screen has a way out, and the result screen restarts in one press (the CEO replays often).
- **Every element that shows words gets a `문구 id`**: `ui_<screen id>_<element>` for labels and buttons (`ui_title_start`, `ui_result_retry`), `tut_<screen id>_<what>` for tutorial lines. Writer writes the final text under that id and engineer uses the same id in code, so never leave a worded element without one and never reuse an id. The wording you write here is a short `임시` line that says what the element must tell the player. Long text means a layout problem.
- The "UI 부품" column is art-director's parts list: name each image part once (`button_primary`, `panel_dialog`, `bar_hp`, `icon_pause`) and reuse the name. Text-only elements need no part.

## `02_design/ui/wireframes.html`

Made on its own card (`[상세] 와이어프레임·GDD`), from the finished `ui_flow.md`, so the first build does not wait for it. On a later card that adds a screen, update it in the same card.

One self-contained HTML file the CEO opens in a browser: every screen from the list, side by side, at the game's aspect ratio. Write it as a file; you do not run code.

- Grey boxes with a 1px border for elements, real labels in a system font, the screen id above each frame. No images, colors only for "button" vs "panel" vs "game area".
- Each screen frame is a `<div>` with `aspect-ratio` set to the game's ratio and `position: relative`; elements use `position: absolute` with percentages, so the layout scales like the game.
- Mark the safe area with a dashed line. Mark the game area (where play happens) with a light fill.
- No scripts, no external files or fonts.

Skeleton:

```html
<!doctype html><meta charset="utf-8"><title>UI 와이어프레임</title>
<style>
body{font:14px system-ui,sans-serif;background:#f4f4f4;display:flex;flex-wrap:wrap;gap:24px;padding:16px}
.screen{width:360px} .screen h2{font-size:13px;margin:0 0 6px}
.frame{position:relative;aspect-ratio:16/9;background:#fff;border:1px solid #333}
.safe{position:absolute;inset:4%;border:1px dashed #999}
.game{position:absolute;background:#e8eef6}
.el{position:absolute;border:1px solid #555;background:#fafafa;font-size:11px;display:flex;align-items:center;justify-content:center;text-align:center}
.btn{background:#ddd;border-radius:4px}
</style>
<div class="screen"><h2>play</h2><div class="frame">
  <div class="game" style="inset:12% 0 0 0"></div><div class="safe"></div>
  <div class="el" style="left:40%;top:5%;width:20%;height:9%">점수 1,240</div>
  <div class="el btn" style="right:5%;top:5%;width:7%;height:12%">II</div>
</div></div>
```

## Report

In the summary's next lines: the number of screens and the one layout decision that matters most. metadata adds `"screens": ["title", "play", ...]` and `"ui_parts": ["button_primary", ...]`. Add `ui/ui_flow.md` and `ui/wireframes.html` to `files`.
