---
name: card-reporting
description: How to finish or block a Kanban card (summary, metadata, block reason). Use before completing, partially completing or blocking any card.
---

# Card reporting

The Producer, the CEO's Discord channel and the next card all read what you write here. Hermes posts the summary's first line to Discord as it is, and the next card receives your summary and metadata as its input.

## Before you complete

Check that every file the card's `산출물` names exists at that path and is not empty. If one is missing, finish it or report `부분 완료` and name it in `not_verified`.

## Summary

- **First line**: one sentence under 150 characters: `상태: 완료 | 부분 완료 | 차단 — <result>`. Hermes posts only this line to Discord and cuts it at 200 characters, so a long line arrives cut in the middle.
- **No file paths anywhere in the summary.** Hermes uploads every path it finds there to Discord as a file. Paths go in metadata.
- **Next lines**: what your SOUL's "Finishing a card" asks for, in 3-5 lines. Conclusion first. No repetition of the card body.
- `완료`: every done criterion of the card is met and checked. `부분 완료`: some are met; say which are not in metadata. Never call untested work done.

## Metadata

Always include these keys, then the role keys from your SOUL:

```json
{
  "artifacts": ["absolute paths of files you created or changed"],
  "checks": ["what you actually ran or checked, with the result"],
  "not_verified": ["what you could not check"],
  "assumptions": ["choices you made where the card was silent"],
  "next_needs": ["what the next card must know or do"]
}
```

## Blocking a card

`[점검]` (environment check) cards never block: write each failure in the card's result table with the exact error and finish as `부분 완료`.

On other cards, block only for these: a tool, key, account or install you do not have; an input file the card names that does not exist; an error you cannot get past after trying twice.

Never block for these; finish the card instead:
- Quality falls short (images off the guide, missing variants, numbers unchecked): keep the best result as `draft` or `가설`, report `부분 완료`, and list what is missing in `not_verified`.
- Where to write, scope or handoff is unclear: use the standard paths in your SOUL and the card. Writing anywhere inside the card's project folder for your own deliverables is allowed.
- Two reasonable options: pick the simpler one and record it in `assumptions`.
- A step your tools cannot do that is not the card's main work (copying or comparing files, checking a byte match, opening a format you cannot read): do the rest, write the step under `not_verified` with what is needed, and finish `부분 완료`. An input file you cannot view (an image without vision): use the other inputs and say so.

Never use Kanban review (`kanban_review`, request changes) on any card. Your self-check happens inside the card; the Producer reviews.

1. Add a `kanban_comment` first, with:
   - what you tried,
   - the exact error or the missing input, quoted,
   - 1-2 ways to fix it (who or what could unblock it).
2. Call `kanban_block` with:
   - `kind`:
     | kind | When |
     |---|---|
     | `dependency` | you need another card's output that is not there yet |
     | `needs_input` | a decision or answer from the Producer or CEO |
     | `capability` | a tool, key, account, permission or install you do not have |
     | `transient` | a failure that may pass (usage or rate limit, network, timeout, server error). Start `reason` with `일시 오류:` and quote the error's first words, e.g. `일시 오류: Codex 사용량 한도 — 필요: 한도가 풀리면 자동으로 다시 시작`; the studio retries it by itself |
   - `reason`: under 150 characters, in plain Korean the CEO understands without the card: `<무엇이 안 됐나> — 필요: <누가 무엇을 하면 풀린다>` (e.g. `이미지 생성 실패(인증 오류) — 필요: CEO가 art-director의 이미지 생성 계정을 다시 연결`). No internal terms such as 인계 방식, 허용 범위 or kind names. Hermes posts it to Discord cut at 160.

## Long cards

On a card that runs long, send a `kanban_heartbeat` with a short progress note at each major step so the board shows you are alive.
