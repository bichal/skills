---
name: agy-image-edit
description: Edit existing images - generative edits through agy (Antigravity CLI, Gemini image models: change/remove/add objects, restyle, recolor, background swap, fix details) and deterministic edits locally (crop, resize, convert, rotate, compress). "gemini" is an alias for agy. Use when the user says "edit this image", "remove/replace/add X in the picture", "change the background", "make it look like X", "resize/crop/convert", "editar imagen".
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy-image-edit: edit images

Pick the engine by the kind of edit. Never overwrite the original.

## 1. Deterministic edits → local, no agy
Crop, resize, rotate, flip, convert format, compress, thumbnails, montage, exact color adjustments. Use ImageMagick (`magick`/`convert`) or Pillow if present (`python3 -c 'import PIL'`). Fast, exact, free.

## 2. Generative edits → agy
Changing *content*: remove/add/replace an object, restyle, change time of day, swap background, repair, extend.

0. **Dependencies:** run `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" --check`; if agy is missing or signed out, follow Step 0 of the `agy-council` skill.
1. Output path: `<name>-edit-<n>.jpg` next to the original (or in `./generated/`).
2. **Run:**
   `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" -m edit -f hydrogen -e low -A <dir of image> "Open <input path> with your image viewing tool. Then use your image editing tool to edit it: <what to change>. Keep everything else identical (composition, framing, colors, text, faces). Print the resulting file path. Do not overwrite the input. Do not run commands."`
   Tested: red→blue recolor kept shape and framing; ~25 s.
3. Collect the file as in `agy-image-gen` step 4: the result lands in agy's `brain/<conversation_id>/` folder as `.jpg` (path in `response`); copy it to the path from step 1. agy always returns JPEG: if the user needs png/webp, convert (`magick in.jpg out.png` or Pillow) instead of renaming.
4. **Compare** original and result with the available image viewing tool: was the requested change made, and was *nothing else* changed (text, edges, faces, resolution)? Generative edits often alter the whole frame or the resolution. If the result drifted, try again with a more constrained prompt; if it still drifts, use mask-like instructions ("only the region around …") or fall back to a local composite (crop the edited region and paste it over the original with Pillow/ImageMagick).
5. **Report** original path, new path and what changed.

## Notes
- Quota and privacy as in `agy-image-gen`; the input image is also sent to Google.
- Edited resolution may differ from the input; say so, and upscale/resize locally if the user needs the original size.
