---
name: gemini
description: Delegate a task to Gemini (Antigravity CLI) instead of doing it in Claude, to use its free quota. Use when the user writes "/gemini" followed by a task, "use gemini to…", "have gemini do it" or similar (fix, explain, research, write code).
---

# Gemini: delegate the task

The text after `/gemini` is the task. Claude doesn't do it: it passes it to Gemini, checks the result and summarizes.

## Steps
1. **Dependencies:** `bash "${CLAUDE_PLUGIN_ROOT}/scripts/gemini-run" --check` → `missing=<agy|none> signed_in=<yes|no>`. If anything is missing or signed out, follow Step 0 of the `council` skill: in cloud sessions install `agy` without asking; then hand the user the sign-in link and send back the code they paste (`agy-auth login` / `agy-auth code`). Then continue with the task.
2. **Mode and effort:**
   - `plan` (read-only, default): explain, research, review, propose.
   - `edit`: only if the task asks to modify files ("fix", "implement", "refactor"). Gemini can edit files but **not run commands**.
   - Effort `low` trivial, `medium` (default) normal, `high` only for complex/delicate. Never xhigh/max.
3. **Run** from the project root with a self-contained task (paths, acceptance criteria, "do not run commands"):
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/gemini-run" -m <plan|edit> -e <low|medium|high> "<task>"`
   Read `response` from the JSON. Low quota lowers the model or skips the call (exit 0 + stderr notice): then do the task yourself or tell the user.
4. **Verify before accepting:** after `edit`, check `git diff` meets the request and touches nothing else. Gemini can be wrong; fix or discard bad output and say so.
5. **Report** briefly: what Gemini did, what changed, what you verified.

## Notes
- Gemini can't run commands (permissions are denied in non-interactive mode): tests/installs are yours.
- Content is sent to Google: no sensitive/school data without the user's OK.
- Env: `COUNCIL_TIMEOUT` (600 s), `COUNCIL_MODEL`, `COUNCIL_FAMILY`, `COUNCIL_MIN_QUOTA`, `COUNCIL_DRYRUN=1`. Bash only (Linux, macOS, Git Bash, WSL). Don't use `--remote-agent`.
