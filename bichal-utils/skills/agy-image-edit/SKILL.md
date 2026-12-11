---
name: agy-image-edit
description: Edit existing images - generative edits through agy (Antigravity CLI, Gemini image models: change/remove/add objects, restyle, recolor, background swap, fix details) and deterministic edits locally (crop, resize, convert, rotate, compress). "gemini" is an alias for agy. Use when the user says "edit this image", "remove/replace/add X in the picture", "change the background", "make it look like X", "resize/crop/convert", "editar imagen".
---

# agy-image-edit: edit images

Pick the engine by the kind of edit. Never overwrite the original.

## 1. Deterministic edits → local, no agy
Crop, resize, rotate, flip, convert format, compress, thumbnails, montage, exact color adjustments. Use ImageMagick (`magick`/`convert`) or Pillow if present (`python3 -c 'import PIL'`). Fast, exact, free.

## 2. Generative edits → agy
Changing *content*: remove/add/replace an object, restyle, change time of day, swap background, repair, extend.

## Step 0: dependencies
`bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-run" --check` → `missing=<agy|none> signed_in=<yes|no>`. If anything is missing or signed out, follow Step 0 of the `agy-council` skill (install in cloud sessions without asking, hand the user the sign-in link, send back the code). Then continue.

1. Copy-safe output path: `<name>-edit-<n>.<ext>` next to the original (or in `./generated/`).
2. **Run:**
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-run" -m edit -f hydrogen -e low -A <dir of image> "Open <input path> with your image viewing tool. Then use your image editing tool to edit it: <what to change>. Keep everything else identical (composition, framing, colors, text, faces). Print the resulting file path. Do not overwrite the input. Do not run commands."`
   Tested: red→blue recolor kept shape and framing; ~25 s.
3. Collect the file as in `agy-image-gen` step 4: the result lands in agy's `brain/<conversation_id>/` folder as `.jpg` (path in `response`); copy it to the `-edit-<n>` path from step 1.
4. **Compare** original and result with the Read tool: was the requested change made, and was *nothing else* changed (text, edges, faces, resolution)? Generative edits often alter the whole frame or the resolution. If the result drifted, try again with a more constrained prompt; if it still drifts, use mask-like instructions ("only the region around …") or fall back to a local composite (crop the edited region and paste it over the original with Pillow/ImageMagick).
5. **Report** original path, new path and what changed.

## Notes
- Quota/privacy as in `agy-image-gen`. Images leave the machine: no private photos or IDs without the user's OK.
- Edited resolution may differ from the input; say so, and upscale/resize locally if the user needs the original size.
