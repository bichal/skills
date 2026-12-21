---
name: agy-sfx
description: Make short sound effects offline (no API key, no network) with scripts/agy-sfx - retro/synthetic presets beep, coin, jump, hit, explosion, laser, powerup, click, whoosh, rain, noise, with tunable pitch, length and seed. Use when the user says "make a sound effect", "generate SFX", "game sounds", "UI click sound", "genera un efecto de sonido". Not for speech or music.
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy-sfx: offline sound effects

Gemini/agy has no audio tool, so this skill does not call agy: it runs a Python-stdlib synthesizer.

`python3 "${BICHAL_PLUGIN_ROOT}/scripts/agy-sfx" sfx <preset> -o out.wav [--dur S] [--freq HZ] [--seed N]`
`python3 "${BICHAL_PLUGIN_ROOT}/scripts/agy-sfx" info out.wav` → duration, rate, peak.

Presets: `beep coin jump hit explosion laser powerup click whoosh rain noise`.

## Steps
1. **Brief:** use (game jump, UI click…), mood, duration. Presets are retro/synthetic; if the user wants realistic recorded-sounding audio, say this can't do it.
2. **Generate:** nearest preset, tune `--freq`/`--dur`; vary `--seed` and `--freq` for variants (3 hits, 3 clicks).
3. **Check** with `info`: peak ~0 is silence, ≥0.99 clipping. You can't listen, so tell the user to.
4. **Convert** if asked: `ffmpeg -i in.wav out.mp3` when ffmpeg exists.
5. **Report** paths and parameters.

Out of scope: speech/TTS (needs an API key) and music.
