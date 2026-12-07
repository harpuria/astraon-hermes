---
name: competitor-analysis
description: Research competitors and a genre for a game direction (comparison table, review themes, sales estimates, genre expectations). Use on market, competitor or genre research cards.
---

# Competitor analysis

## Depth

- **가볍게** (default): 5 titles (2 hits, 2 mid, 1 weak), at most 10 searches, no sales estimates, review themes from the 3 biggest titles. Keep the genre expectations section.
- **깊게** (only when the card says so): everything below.

## Pick the sample

- 6-10 titles in the target genre and platform: 2-3 clear hits, 2-3 mid performers, 2-3 weak or failed ones. Weak performers show what does not work; never compare hits only.
- Prefer titles released in the last 3 years, plus at most 2 older genre-defining ones.
- Write in one line why each title is in the sample.

## Comparison table

Columns: title, platform, release date, price and monetization, review count and rating (with the date checked), estimated sales or downloads (`추정`, with method), core loop in one line, what players praise, what players complain about.

## Where numbers come from

- Official store pages for release date, price and review counts (확인한 사실, with the date checked).
- Third-party trackers for estimates. Name the site and the date.
- Sales estimates: state the method and the range, e.g. "review count × multiplier, multiplier range from <source>". Give a range, not one number, and label it `외부 추정`. Mobile downloads from third-party rank trackers are `외부 추정` too.
- If two sources disagree a lot, show both.

## Review themes

- For each title read enough recent reviews (positive and negative) to find repeated themes. Do not mass-scrape; read store pages and permitted APIs.
- Group them: 3-5 praise themes and 3-5 complaint themes across the sample, each with how many titles show it. Quote at most one short line per theme.
- Complaints shared by many titles are the best differentiation opportunities.

## Genre expectations

Add a section "장르 관례와 플레이어 기대" to the report: what players of this genre expect to find (e.g. a tutorial in the first minute, a daily reason to return, a way to undo mistakes), each with how many sample titles have it. Mark each as `필수로 보임` (almost all titles), `흔함` or `일부`. game-designer uses this list to decide which conventions to follow and which to break; it is a map of the genre, not a recipe.

## Small team angle

End with 2-3 ways a small team could be found in this market (a niche, a channel, a complaint nobody solves) and the risks. Tag every line as 확인한 사실, 계산한 값, 외부 추정, 해석 or 미확인.
