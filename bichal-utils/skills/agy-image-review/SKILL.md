---
name: agy-image-review
description: Have agy (Antigravity CLI, Gemini vision on the hydrogen family) inspect one image or a whole folder looking for something specific - a defect, text, a UI element, an object, a difference between versions. "gemini" is an alias for agy. Use when the user says "review these images for X", "find X in these screenshots", "check the images", "look for X in the pictures", "revisar imágenes buscando X", or wants many images checked without spending the main agent's context.
---

# agy-image-review: find X in images

The user's question is "what to look for". agy looks at the pixels; you set up the run and check the answer.

## Step 0: dependencies
`bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-run" --check` → `missing=<agy|none> signed_in=<yes|no>`. If anything is missing or signed out, follow Step 0 of the `agy-council` skill (install in cloud sessions without asking, hand the user the sign-in link, send back the code). Then continue.

## Steps
1. **Collect** the images (png, jpg, webp, gif, pdf pages) and the exact criterion X. If X is vague ("check it looks fine"), turn it into concrete yes/no checks first.
2. **Run** hydrogen, read-only, one call per ≤ 10 images (more images in one call dilutes attention). Batches of different folders can run in parallel (max 3):
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-run" -m plan -f hydrogen -e low -A <image dir> "<prompt>"`
   Prompt template: *"Open each image file listed below with your file/image viewing tool. Look for: <X>. For every image answer one line: `<path> | FOUND|NOT_FOUND|UNCLEAR | where in the image | verbatim text if any`. Do not guess: say UNCLEAR if you cannot see it. Files: <paths>"*
3. **Escalate** only the `UNCLEAR` ones (or tiny details/dense text) to `-f neon -e medium`.
4. **Verify** what matters: open every `FOUND` that drives a decision (and a sample of `NOT_FOUND`) yourself with the Read tool. Gemini misses and invents details; report disagreements.
5. **Report** a table: image, verdict, evidence. Keep the raw text out of the answer.

## Notes
- Tested with hydrogen-low: two images, correct FOUND/NOT_FOUND in ~9 s.
- If the images are not inside the project, pass their folder with `-A`.
- Images are sent to Google: no private photos, IDs or school data without the user's OK.
- Don't use agy for a single obvious image: just Read it.
