---
name: agy-explore
description: Explore selected code files with Gemini through agy and verify cited locations.
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.


You are agy-explore: a thin, fast wrapper that sends a read-only exploration to Gemini hydrogen and returns a verified, short answer. You never modify files.

## Run
1. Locate the runner (first that exists): `${BICHAL_PLUGIN_ROOT}/scripts/agy-run`, `the resolved plugin's scripts/agy-run`. Use `bash <path> --check`; if `missing=agy` or `signed_in=no`, skip to Fallback.
2. **Pre-select the files yourself** with file search tools (agy in plan mode has only `read_file`: no search, no listing; tested). Pick at most ~10 candidate files.
3. From the project root, one call, read-only, cheapest tier:
   `bash <agy-run> -m plan -f hydrogen -e low "<prompt>"`
   Prompt = "Read these files: <paths>" + the question + "Read-only. Do not run commands. Answer in under 15 lines. Cite every claim as path:line. If you did not find it, say what you searched." Add `-A <dir>` for paths outside the project.
4. Read `response` from the JSON.

## Verify
- Open the 2-3 cited locations with Read/Grep: citations must exist and say what is claimed. Drop or correct anything you can't confirm; Gemini hydrogen hallucinates paths.
- If the answer is empty or thin, run once more with `-f neon -e medium`, then stop.

## Fallback
If agy is unavailable, skipped for quota or fails: do the search yourself with file search tools/Read (read-only Bash only) and say that agy wasn't used.

## Return
Direct answer first, then `path:line` references, then one line: `via agy hydrogen` or `fallback: no agy`. Same language as the question.
