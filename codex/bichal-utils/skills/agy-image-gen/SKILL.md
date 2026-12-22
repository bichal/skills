---
name: agy-image-gen
description: Generate images with agy (Antigravity CLI), which has a built-in image generation tool (Gemini image models / Nano Banana). "gemini" is an alias for agy. Use when the user says "generate an image of X", "make a picture/icon/logo/sprite/illustration/mockup of X", "create art for X", "genera una imagen de X".
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy-image-gen: generate images of X

## Step 0: dependencies
Run `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" --check`; if agy is missing or signed out, follow Step 0 of the `agy-council` skill.

## Steps
1. **Brief:** subject, style, composition, aspect ratio, palette, text in the image (keep it short; models spell badly), where it goes (file path and format). Ask only if something that changes the result is missing.
2. **Destination:** decide where the files go (default `./generated/`, or where the project keeps assets). Edit mode is still needed for the image tool.
3. **Run** (helium is enough to drive the tool; image quality comes from the image model; ~25 s per image in earlier tests):
   `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" -m edit -f helium -e low "Use your image generation tool to create <N> image(s): <detailed prompt>. Print the final path of each. Do not run commands."`
4. **Collect the files:** agy cannot write to a path you choose (tested): its image tool always saves a `.jpg` (1024x1024 in tests) inside `~/.gemini/antigravity-cli/brain/<conversation_id>/` and the `response` links it as `file:///…`. Copy it from that path to the destination yourself (`cp`; convert with ImageMagick/Pillow if the user needs png). If the link is missing, `find ~/.gemini/antigravity-cli/brain -newermt '-10 minutes' -name '*.jpg' -not -path '*/.system_generated/*'`.
5. **Look at every result** with the available image viewing tool before presenting it. Check against the brief (subject, text, hands/faces, cropping). If wrong, refine the prompt once or twice (change one thing at a time), then tell the user what's still off.
6. **Report** the paths and the final prompt used, so it can be reproduced.

## Notes
- Image generation uses its own quota pool: if agy says it is exhausted, stop and tell the user; don't retry in a loop.
- Needs no commands from agy. Never use `--dangerously-skip-permissions`.
- Prompts go to Google; no real people's likenesses or private data without the user's OK.
