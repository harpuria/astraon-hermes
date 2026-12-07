---
name: store-copy
description: Write the text that presents the game outside it - one-line pitch, short and long store descriptions, feature bullets and update notes - in Korean and English, from the game as built. Use on a [문구] 스토어 소개 card, and on a [문구] 출시 서류 card (privacy policy, data declaration and age rating drafts).
---

# Store copy

Text for store pages, portals and announcements. It describes the game that exists, in the game's voice, and promises nothing the build does not have.

## Inputs

- `02_design/gdd.md` (`## 한눈에`, features marked `구현됨`), `concept.md` (one-liner, pillars), `02_design/text/voice.md` (voice, glossary).
- The card: which platforms and their limits (title length, short description length, number of bullets). If the card gives no limits, write to the defaults below and say so in `assumptions`; never invent a store's current rules.
- `01_research/` if it exists: how comparable games present themselves (as context, never to copy).

## Deliverable: `02_design/text/store.md`

In Korean and English, each:

- **한 줄 소개** (about 40 Korean characters / 80 English): what the player does and why it is different. No genre list, no superlatives.
- **짧은 설명** (about 80 / 160): the hook plus one concrete detail.
- **긴 설명** (3 short paragraphs): what you do, what makes each run or session different, who it is for. Then 3-5 **특징** bullets, each a thing the player does or gets, verbs first.
- **키워드** (5-10): words a player would search, from the game's real features.
- **업데이트 노트** (only when the card asks): from the latest `DEVLOG.md` entries, in the player's words.

## Rules

- Only features marked `구현됨`. Planned features are not selling points.
- No comparisons to named games, no "best", "addictive" or rankings, no claims about awards, reviews or player counts.
- The glossary's terms, exactly.
- Screenshots and images are art-director's (`store-assets`); you write captions for them only when the card asks.

## Release documents (`[문구] 출시 서류`)

Drafts a person checks and submits; you give no legal advice and the drafts say so. Inputs, and nothing else: `01_research/store_specs.md` (section `출시 서류`: what each store asks, in its words) and `04_build/game/qa/data_inventory.md` (what the game actually collects). Never assume a fact that is not in them.

Write in `02_design/text/release/`, Korean first, then English where a store needs English:
- `privacy_policy.md`: the developer name and contact as `<확인 필요>` placeholders, what is collected and why (only rows of the inventory with 수집함 = 예), third-party services by name with a link to their own policy, retention, the player's rights and how to ask, children (whether the game targets them), the date. If the inventory says nothing is collected, say so plainly.
- `data_declaration.md`: one section per store form, each question in the store's words, your answer, and the inventory row it comes from.
- `age_rating.md`: each questionnaire item, the answer from the design documents (`gdd.md`, `concept.md`: violence, fear, language, gambling-like mechanics, purchases, user interaction), and why.
- Every answer without a source in the two inputs is `확인 필요: <무엇을 누가>`. The top of each file: `초안 — 법률 검토가 아니며 제출 전 사람이 확인해야 합니다.`

metadata adds `"release_docs": [<paths>]` and `"to_confirm": <count>`.

## Report

metadata adds `"store_file": "<absolute path>"` and `"limits_assumed": [...]`.
