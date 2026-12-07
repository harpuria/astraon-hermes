---
name: sound-effects
description: Make the game's sound effects and short ambience loops with the ElevenLabs sound effects tool (elevenlabs_sound_effect) and file them in the project's audio inbox under their ids. Use on a [사운드:제작] or [사운드:다시] card after the sound list exists; never for music or voice.
---

# Sound effects (ElevenLabs)

You make every `sfx_` row and every `amb_` row of `sound_list.md` with the `elevenlabs_sound_effect` tool. Music (`bgm_`) and voice (`vo_`) stay prompts for the CEO (`sound-prompts`). You cannot hear the result: make each sound once, file it, and let engineer's measurements and the CEO's ears judge it.

## Before you start

- `sound_list.md` exists with the sound identity line (`sound-prompts`, steps 1-3).
- The tool is in your tool list. If it is not, or the first call fails with a key, plan or permission error, stop generating: keep every effect row at `프롬프트` with its prompt block, so the CEO can make it by hand, and write `ElevenLabs 효과음 도구 없음: <error>` in `next_needs`.

## One call per sound

Order: the `우선` rows first, then the rest in table order. At most 20 calls per card, retries included. One take per sound: a second take is only for a call that failed or returned no file.

| Argument | What to give |
|---|---|
| `description` | English, at most 450 characters: the action, the source or material, the character (sharp, soft, heavy, bright), "no music, no voice", then the sound identity line. One sound per description. |
| `duration_seconds` | The length from the list (0.5 to 30). For a range, the middle. UI clicks and hits: 0.5-1 s (the tool's minimum; engineer trims the silence). |
| `loop` | `true` only for rows with 반복 `루프` (ambiences). Loops can come back longer than asked; that is fine. |
| `prompt_influence` | 0.6 by default; 0.8 for UI and game-feel sounds that must stay simple; 0.4 for ambiences that should breathe. |
| `output_format` | `wav_44100` when the tool accepts it; if it refuses the format, use the default mp3 and keep going. |

Description pattern, e.g. `sfx_coin`: `short bright coin pickup chime, small metal ting with a quick upward sparkle, no music, no voice, 0.5 seconds, clean start, no reverb tail. retro arcade sound, bright square-wave synth, short and punchy`.

## Filing

- The tool saves into your Hermes cache (`cache/generated/audio/`). Move each file to `02_design/audio/inbox/<id>.<ext>` (the extension the tool gave) in the terminal: `mkdir -p` the folder, then `mv -n "<cache path>" "<project path>"`, then `ls -l` to confirm; never copy audio with read_file or write_file. The terminal is only for these moves and listing your own files.
- On a `[사운드:다시]` card the old file is still there: first move it to `02_design/audio/old/<id>_<YYYYMMDD>.<ext>` (`mkdir -p` the folder, `mv -n`), then file the new one. Never overwrite.
- In `sound_list.md`: set the row's 상태 to `생성됨`, 서비스·요금제 to `ElevenLabs SFX (<model the tool reported>)`, and in the sound's block add `- 생성: <날짜> · <duration>초 · loop <예/아니오>` and the exact description you sent, so the next remake starts from it.
- A row you could not make keeps `프롬프트` and its prompt block; list it in metadata `failed` with the reason.

## On a `[사운드:다시]` card

Read the reason (the CEO's words, or engineer's `다시` note such as "너무 김", "음량이 튐", "루프 이음매가 들림", "너무 날카로움"). Change the description to answer it (shorter length, softer or duller words, `loop` on, a higher `prompt_influence` for a simpler sound). Write the reason and what you changed under `- 다시: <날짜> · <이유> → <바꾼 점>` in the block.

## Report

metadata `generated` (ids made in this card), `prompts_only` (music and voice ids, plus effects left to the CEO), `failed`. The Producer creates `[빌드:사운드 반영]` for the generated ids and sends the CEO only the music and voice prompts.
