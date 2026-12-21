---
name: agy
description: Delegate a task to agy (Antigravity CLI, Gemini models) instead of doing it in Claude, to use its free quota. "gemini" is an alias for agy. Use when the user writes "/agy" or "/gemini" followed by a task, "use agy/gemini to…", "have gemini do it" or similar (fix, explain, research, write code).
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy: delegate the task

The text after `/agy` is the task. Delegate the task to Gemini when requested, verify the result and summarize.

## Steps
1. **Dependencies:** `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" --check` → `missing=<agy|none> signed_in=<yes|no>`. If anything is missing or signed out, follow Step 0 of the `agy-council` skill: ask before installing `agy`, then guide the user through sign-in (`agy-auth login` / `agy-auth code`). Then continue with the task.
2. **Mode and effort:**
   - `plan` (read-only, default): explain, review, propose. agy only has `read_file` here (no search, no directory listing): find the files with file search tools and put the exact paths in the task.
   - `edit`: only if the task asks to modify files ("fix", "implement", "refactor"). Gemini can edit files but **not run commands**.
   - Effort `low` trivial, `medium` (default) normal, `high` only for complex/delicate. Never xhigh/max.
3. **Run** from the project root with a self-contained task (paths, acceptance criteria, "do not run commands"):
   `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" -m <plan|edit> -e <low|medium|high> "<task>"`
   Read `response` from the JSON. Low quota lowers the model or skips the call (exit 0 + stderr notice): then do the task yourself or tell the user.
4. **Verify before accepting:** after `edit`, check `git diff` meets the request and touches nothing else. Gemini can be wrong; fix or discard bad output and say so.
5. **Report** briefly: what Gemini did, what changed, what you verified.

## Notes
- Gemini can't run commands (permissions are denied in non-interactive mode): tests/installs are yours.
- Content is sent to Google: no sensitive/school data without the user's OK.
- Options: `-f hydrogen|neon|carbon` forces a family (default: low→hydrogen, otherwise neon; carbon only on request), `-A <dir>` gives agy another directory, `-d <dir>` runs elsewhere. Heavy-family guard: `AGY_HEAVY_FAMILY` (carbon).
- Env: `AGY_TIMEOUT` (600 s), `AGY_MODEL`, `AGY_FAMILY`, `AGY_MIN_QUOTA`, `AGY_DRYRUN=1`. Bash only (Linux, macOS, Git Bash, WSL). Don't use `--remote-agent`.
