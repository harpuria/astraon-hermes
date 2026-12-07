---
name: ceo-forms
description: Handle CEO messages written in the studio's optional forms ([플레이 결과], [신규 기능], [기능 개선], [버그]) and free-text messages of the same kind; route each part to the right cards and show a short 정리본 only when the meaning is unclear. Use when a CEO message is play feedback, a feature request, an improvement or a bug report, with or without a form.
---

# CEO forms (선택 양식)

Every form is optional and only a convenience. The CEO may always write freely, in any order, in one line. Never ask the CEO to use a form, never reject or delay a message because it is not in a form, and never point out missing form fields. A form only makes the routing below certain; free text goes through the same routing, decided by you.

## For every message of these kinds

1. Save the message word for word in the project's `00_inbox/<YYYY-MM-DD>_<kind>.md` (kind: `play`, `feature`, `improve`, `bug`; never overwrite, add `_2`) and add one line to `00_inbox/index.md`. Play feedback also goes to `05_playtest.md` as usual.
2. Split a message that mixes kinds and handle each part.
3. Unclear what the CEO means (which feature, a new feature or an improvement, how big a change): reply with a 정리본 in the matching form below, filled from the CEO's words, with one line `이렇게 이해했어요. 맞으면 진행할게요` and create no card for that part until the CEO answers. Clear: create the cards in the same turn and do not show a 정리본.

## Routing

### [플레이 결과] (play test result)

```markdown
### [플레이 결과] <빌드 카드 ID 또는 "최신">
- 기기: · 플레이 횟수:
- 확인할 것: 1. <예 / 아니오 / 애매> — <이유>  2. ...
- 좋았던 것:
- 거슬린 것: [구체] ... / [느낌] ... / [문구] ...
- 이번에 제일 먼저 고칠 것:
```

- `확인할 것` answers are numbered like the build's `플레이 가능` "이번에 확인할 것". Record each as the build's 확인 결과 (예 / 아니오 / 애매 with the reason) in `05_playtest.md`; the doc sync moves them to `gdd.md`, and the G2 check uses them.
- `[구체]` → `[빌드:수정]`; `[느낌]` → `[상세] 피드백 해석` with its `[빌드:수정]` child; `[문구]` → `[문구]` with its `[빌드:문구 반영]` child (`producer-playbook`). Unmarked lines: decide as for free feedback.
- `제일 먼저 고칠 것` goes first in the repo lane; the rest follow.

### [신규 기능] (new feature)

```markdown
### [신규 기능] <기능 이름>
- 왜: / 플레이어가 하는 것: / 규칙: / 다 됐다고 볼 기준: / 하지 않을 것: / 급한 정도: <지금 / 다음 빌드 이후 / 언젠가>
```

- `지금` or `다음 빌드 이후`: a `[상세]` card for game-designer quoting the request word for word (it refines it into a feature spec instead of starting over), a systems-designer card if the rules carry numbers (they are proposals), and the `[빌드]` child; `[문구]` and wireframe updates as the playbook says for a new feature.
- `언젠가`: no card; add it to `gdd.md`'s `제안` through the next game-designer card, and say so in one line.

### [기능 개선] (improvement)

```markdown
### [기능 개선] <대상 기능 이름>
- 지금: / 바꿀 것: / 왜: / 그대로 둘 것: / 다 됐다고 볼 기준: / 급한 정도:
```

- Within the existing rules (a value, a behaviour or one screen changes): `[빌드:수정]` at once, quoting it, no designer card.
- The rules or structure change (a new resource, a different progression, a changed screen flow): a `[상세]` card for game-designer to update the feature spec first, then the `[빌드:수정]` child.
- Unsure which: say in your reply `작은 수정으로 진행할게요` or `기획 먼저 고칠게요` and go ahead.
- Quote `그대로 둘 것` in every card: engineer must not change it, and it is a check for the build.

### [버그] (bug report)

```markdown
### [버그] <한 줄 요약>
- 어디서: / 무엇을 했더니: / 무슨 일이: / 기대한 것: / 얼마나 자주: / 기기 · 빌드: / 심각도: <게임 진행 불가 / 불편 / 보기 안 좋음>
```

- Severity maps to engineer's `qa/bugs.md`: 게임 진행 불가 → `높음`, 불편 → `보통`, 보기 안 좋음 → `낮음`.
- `높음`: one `[빌드:수정]` card now, quoting the report (engineer adds the bug row first). Otherwise: add it to the next `[빌드:수정]` card of the project, or create one if none is coming.
- Attachments (screenshots, recordings): save them next to the inbox file with the same name and list them in the card.
