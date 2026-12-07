---
name: sound-prompts
description: Plan a game's sounds (the list, ids, file names, sound identity) and write ready-to-paste prompts for the music and voice the CEO makes, plus fallback prompts for effects. Use first on a [사운드:제작] or [사운드:다시] card; effects are then made with the sound-effects skill.
---

# Sound prompts

This skill makes the plan every sound follows. Effects and short ambiences are then made by you with the `sound-effects` skill. Music and voice are made by the CEO: they copy your prompts into AI services, generate a few takes, listen, and drop the chosen file into the inbox under the exact name you gave. Make that loop quick: copy, paste, generate, save.

## 1. Build the list

Start from the sound rows of the `콘텐츠 목록` in `first_build.md`. If it has none, derive the list from the feature specs and `ui_flow.md`: every player action that needs an answer, every result (hit, score, fail, clear), every screen change, and the music each screen needs. Keep the first build small: about 8-15 effects, 1-2 music tracks, voice only if the design needs it. Mark the 3-6 sounds that matter most for feel as `우선`.

## 2. Sound identity

At the top of `sound_list.md`, one short paragraph in Korean and one line in English that goes into every prompt:

- era and style (e.g. 8-bit chiptune, soft synth, orchestral, acoustic)
- sources (square waves, analog synth, marimba, strings, foley)
- tempo range and energy for music
- mood words that match `목표 경험`
- loudness character (punchy and short, soft and airy)

Example English line: `retro arcade sound, bright square-wave synth, short and punchy, clean with no reverb tail`

## 3. `02_design/audio/sound_list.md`

```markdown
# 사운드 목록
## 한눈에
(사운드 정체성 2줄, 총 개수, 먼저 만들 것)

## 사운드 정체성
...

| id | 종류 | 쓰임(화면·순간) | 길이 | 반복 | 우선 | 상태 | 서비스·요금제 |
|---|---|---|---|---|---|---|---|
| sfx_jump | 효과음 | play · 점프 시작 | 0.2~0.4초 | 아니오 | 우선 | 프롬프트 | |
| bgm_play | 음악 | play · 플레이 중 | 60~90초 | 루프 | 우선 | 프롬프트 | |
```

Status values: `프롬프트` (prompt written, the CEO makes it), `생성됨` (you made it with the tool, file in inbox), `받음` (the CEO's file in inbox), `반영됨` (in the game), `다시` (remake). You set `생성됨`; the Producer sets the others.

Then one block per sound, in the table's order:

````markdown
### sfx_jump — 점프 (효과음, 우선)
- 파일: `02_design/audio/inbox/sfx_jump.wav`
- 길이: 0.3초 / 반복 없음 / 끝은 바로 끊김
- 서비스: 효과음 생성 서비스 (예: ElevenLabs Sound Effects)
- 변형 A:
```
short upward jump sound, retro arcade sound, bright square-wave synth, quick pitch rise, 0.3 seconds, clean with no reverb tail
```
- 변형 B: ...
- 고를 때: 다른 효과음보다 작고 가볍게. 연속으로 눌러도 귀가 피곤하지 않은 것
````

## 4. Prompt formats by service type

Name the service type and give a common example; the CEO may use another service of the same type.

**Sound effects** (you make these with the `sound-effects` skill; still write the prompt block, so the CEO can make a sound by hand if the tool is unavailable)
- One sound per prompt: the action, the material or source, the character (sharp, soft, heavy), the length in seconds, and the identity line.
- Ask for a clean start, no music, no voice, and no long tail unless it is an ambience.
- Ambiences and loops: ask for "seamless loop" and give the length.

**Music** (Suno, ElevenLabs Music and similar)
- Style field: genre and era, instruments, tempo in BPM, mood, the identity line, and `instrumental` (no vocals) unless the design wants a song.
- Structure: for loops, ask for a steady track without intro or ending and give the length; for title or result screens, a short track with a clear ending.
- Never name artists, songs or games. Keep the style field short enough for the service (about 200 characters is safe).
- Add a "만든 뒤" note: cut to a clean loop point if the service adds an intro or fade.

**Voice** (Hermes `text_to_speech` or a voice service)
- The exact line in the game's language, the voice character (age range, energy), speed, and the emotion. No real person's voice.

## 5. Where files go

- Inbox: `02_design/audio/inbox/<id>.wav` (or `.mp3` if the service only gives mp3). The exact id is the file name; one file per id.
- Effects you made are already there (`sound-effects`). The rest is for the CEO:
- From the Mac: drop the file in that folder in Finder.
- From another device: attach the file in Discord with the message `사운드 <id>`; the Producer saves it to the inbox under that name.
- When the CEO says "사운드 넣었어", the Producer creates a `[빌드:사운드 반영]` card and engineer brings the files into the game.

## 6. On a `[사운드:다시]` card

Read the reason (the CEO's words, or engineer's note such as "음량이 튐", "루프 이음매가 들림", "너무 김"). Effects: make them again with the `sound-effects` skill. Music and voice: rewrite only those prompts, keep the ids, add one new variation that addresses the reason, and set their status back to `프롬프트`.

## Report

Summary: effects made, music and voice prompts written, the identity in one line, the priority ids. The Producer sends the CEO only the music and voice prompts (priority first); the full list stays in the file.
