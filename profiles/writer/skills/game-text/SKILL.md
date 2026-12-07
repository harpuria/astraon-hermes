---
name: game-text
description: Write and translate a game's player-facing text - character lines, event and story text, choice labels, endings, tutorial and UI wording - into one string table with ids, limits and a voice guide; also story subjects (story.md) and taking over an existing game's text. Use on every [문구] card except store copy.
---

# Game text

All player-facing text lives in one table, the way numbers live in the balance CSVs. Engineer loads it as data and never writes wording; the CEO's wording feedback comes back to you as ids to rewrite.

## Inputs

- `02_design/first_build.md`: `목표 경험`, the feature specs (what each event, choice and ending does), `첫 60초`, `구간 의도`, and the text rows of the `콘텐츠 목록` (`종류: 텍스트`: id prefix, how many, what each must convey, where it shows).
- `02_design/ui/ui_flow.md`: screen ids and the UI elements that carry text, each with its `문구 id`; use those ids exactly. Their sizes hint at `max_width`.
- The event list (in `first_build.md` or `gdd.md`) and `02_design/text/story.md`, in a game carried by text: what each event is about and what each choice does.
- `concept.md` (pillars, tone) and `02_design/text/voice.md` if it exists.
- Existing `02_design/text/strings.csv`: never overwrite it; add and edit rows with the patch tool. When the card names ids, a prefix or a screen, search for those rows (`search_files` on the id or prefix) and read only them and their neighbours (the same event or screen), not the whole table.

## `voice.md` (first card of a project, then kept)

One short page:

- **게임의 목소리**: who is speaking to the player (a narrator, the world, nobody), register (반말/존댓말/문어체), sentence length, humor or none, what the text never does (explain mechanics in story text, break the fourth wall, exclamation marks).
- **인물별 말투**: for each speaking character, 3-5 lines: how they talk, a word they favor, a word they would never say, how they address the player, and two sample lines.
- **용어집**: the game's own nouns and the fixed English for each (`신뢰 = Trust`), so UI, story and store copy agree.
- **영어 방침**: tone for the English (formal or casual), and anything that should not be translated literally.

## `strings.csv`

One row per string. Columns:

`id, kind, context, speaker, ko, en, max_width, status, notes`

- `id`: lowercase English with underscores, grouped by prefix: `ui_`, `tut_`, `event_<nn>_body`, `event_<nn>_choice_a`, `event_<nn>_result_a`, `ending_<name>_title`, `ending_<name>_body`, `char_<name>_<situation>_<n>`. Use the designer's ids and prefixes where the documents give them (`문구 id` in `ui_flow.md`, text rows of the `콘텐츠 목록`, the event list); engineer's code uses the same ids, so an id of your own for an element that already has one breaks the build.
- `kind`: `ui`, `tutorial`, `story`, `choice`, `result`, `dialogue`, `ending`, `system`.
- `context`: where and when the player reads it, in a few words (화면 id, 직전 상황). Translators and engineer rely on it.
- `speaker`: the character, `narrator` or empty.
- `ko`, `en`: the text. Line breaks as `\n`. Placeholders in braces, identical in both languages.
- `max_width`: the limit in width units, the same for both languages: Hangul, CJK and full-width characters count 2, Latin letters, digits, spaces and punctuation count 1, a `{placeholder}` counts 6 unless `notes` says `width:<n>`, `\n` is not counted. So `max_width` 12 holds 6 Hangul characters or 12 Latin ones. Take it from the UI flow when it gives sizes, otherwise estimate and mark `추정` in `notes`. You count roughly; the build's `text` check counts exactly and sends back what does not fit.
- `status`: `초안`, `확정` (the CEO approved or left it through two builds), `가설` (unsure), `폐기`.

## How to write

1. **Start from what the player must understand or feel at that moment**, taken from the spec, then write the shortest line that does it in the voice.
2. **Choices**: the label says what the player does, in the same grammatical form across a set; it never reveals more of the outcome than the design shows, and never less than the design promises. Two choices must not read as the same act.
3. **Results and endings**: say what changed because of the player's choice; an ending names what the player's run amounted to, without summarizing the rules.
4. **Tutorial and UI**: verbs first, one idea per line, the game's own nouns from the glossary. No story voice in buttons.
5. **Rhythm**: in a text-heavy game, vary sentence length and keep paragraphs to what one screen shows without scrolling, unless the design says it scrolls.
6. **Reading time**: for story text, estimate reading time (Korean about 8-10 characters per second for comfortable reading) and keep it consistent with `목표 수치` such as run length; flag in `open_questions` when the text the design asks for cannot fit the time targets.
7. **English**: translate after the Korean is settled, line by line with the context; keep jokes and wordplay by meaning, not by form, and note where you replaced one.

## Story subjects (`[문구] 소재 제안`)

For a game carried by text, the designer gives the structure (how many events, how many choices each, which values exist, how it ends) and you propose what the events are about. Write `02_design/text/story.md`:

- **바탕** (half a page): the world, who the player is, the central conflict, the tone. It must serve the pillars and `목표 경험` in `concept.md`.
- **인물**: the recurring people, 2-3 lines each (what they want, how they pressure the player).
- **소재 표**: one row per event the structure asks for, plus about a third more so the designer can drop some.

  | id | 소재 한 줄 | 선택 A가 뜻하는 것 | 선택 B가 뜻하는 것 | 걸려 있는 것 | 비고 |
  |---|---|---|---|---|---|
  | event_07 | 가뭄 든 마을이 비를 청한다 | 들어준다: 한 마을을 살림 | 거절한다: 질서를 지킴 | 믿음 대 공정 | 3번 사건의 뒤를 잇는다 |

  `걸려 있는 것` names the values in tension in words; never write numbers or effects. Each row's two choices must be different acts a reasonable player could defend. Spread the subjects: no two rows with the same dilemma in different clothes.
- **결말 소재**: one line per ending the structure names: what that run meant.

Use the designer's ids if the documents give them, otherwise `event_<nn>` and `ending_<name>`; these ids stay for the strings. game-designer's `[상세] 사건 구성` card decides which rows are used and what each choice does. You write the strings on a later `[문구]` card from that event list, not from your own table. No borrowed plots, names or lines.

## Existing text (`[문구] 기존 문구 정리`)

Engineer exported a game's current text to `04_build/game/qa/strings_export.csv` (`id, ko, en, where, max_width, notes`). Read it and the design documents, then:

1. Write `voice.md` from the text as it is (the voice the game already has), noting where it is inconsistent.
2. Create `strings.csv` with **every export id unchanged**. First pass: keep each line's meaning; fix wording, tone and consistency against `voice.md`; write the English. Do not restructure events or add lines.
3. A line whose effect or meaning you cannot confirm from the documents: keep its meaning as exported, mark it `가설` and list it in `open_questions`.
4. More than about 80 strings: do the first 80 in export order and name the rest in `remaining`.

## Rewrites from feedback

The card quotes the CEO. Find the rows by id or by the quoted text with `search_files` instead of reading the table. Change only the ids the feedback touches (and lines that must stay consistent with them), keep the ids, update both languages, and write one line per change in metadata `changed`. If the feedback is really about what happens (a choice feels unfair, an ending is missing), do not fix it with wording: list it in `open_questions` for the Producer.

## Self-check before finishing

- every text row the design asks for has a string; no id renamed or reused
- every string is inside `max_width` in both languages by the width rule (list any you could not fit in `over_limit`)
- placeholders match between `ko` and `en`
- the voice guide is followed: read five random lines per character against `voice.md`
- no line states an effect the design does not have
- no borrowed lines or names

## Report

metadata per your SOUL. `samples`: three lines that show the voice (one story or dialogue, one choice, one ending or result).
