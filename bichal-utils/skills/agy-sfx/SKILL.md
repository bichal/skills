---
name: agy-sfx
description: Make short sound effects offline (no API key, no network) with scripts/agy-sfx - retro/synthetic presets beep, coin, jump, hit, explosion, laser, powerup, click, whoosh, rain, noise, with tunable pitch, length and seed. Use when the user says "make a sound effect", "generate SFX", "game sounds", "UI click sound", "genera un efecto de sonido". Not for speech or music.
---

# agy-sfx: offline sound effects

Gemini/agy has no audio tool, so this skill does not call agy: it runs a Python-stdlib synthesizer.

`python3 "${CLAUDE_PLUGIN_ROOT}/scripts/agy-sfx" sfx <preset> -o out.wav [--dur S] [--freq HZ] [--seed N]`
`python3 "${CLAUDE_PLUGIN_ROOT}/scripts/agy-sfx" info out.wav` → duration, rate, peak.

Presets: `beep coin jump hit explosion laser powerup click whoosh rain noise`.

## Steps
1. **Brief:** use (game jump, UI click…), mood, duration. Presets are retro/synthetic; if the user wants realistic recorded-sounding audio, say this can't do it.
2. **Generate:** nearest preset, tune `--freq`/`--dur`; vary `--seed` and `--freq` for variants (3 hits, 3 clicks).
3. **Check** with `info`: peak ~0 is silence, ≥0.99 clipping. You can't listen, so tell the user to.
4. **Convert** if asked: `ffmpeg -i in.wav out.mp3` when ffmpeg exists.
5. **Report** paths and parameters.

Out of scope: speech/TTS (needs an API key) and music.
