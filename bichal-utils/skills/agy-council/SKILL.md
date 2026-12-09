---
name: agy-council
description: Ask agy (Antigravity CLI, Gemini models) for an independent review of code Claude just wrote. "gemini" is an alias for agy. Use when the user says "council", "agy council", "have agy/Gemini review it", or wants a second opinion on changes, and when the agy-council-auto hook reports missing dependencies.
---

# agy council: Claude codes, agy reviews

## Step 0: dependencies and sign-in
Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-council-review" --check` → `os=<os> missing=<list|none> signed_in=<yes|no>`.
(Windows without Git Bash/WSL: use `agy-council-review.ps1 -Check` from the manual install, `install.ps1`.)
If `missing=none signed_in=yes`, go to Step 1.

**Install `agy`** (if missing):
- **Cloud session** (`CLAUDE_CODE_REMOTE=true`): the container is thrown away at the end, so install without asking: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" install`.
- **User's own machine:** ask first with **AskUserQuestion** ("Council needs agy. Install it?"). **No** → `mkdir -p ~/.cache/agy && touch ~/.cache/agy/declined` (the hook stops nagging) and continue without council. **Yes** → run the same `agy-auth install` (official installer, verifies SHA512; source: https://antigravity.google/docs/cli/install). Then `rm -f ~/.cache/agy/declined`.
- Windows PowerShell: `irm https://antigravity.google/cli/install.ps1 | iex`. The npm/pip packages named `agy` are NOT this CLI. Install `git` via the system package manager, after asking.

**Sign in** (if `signed_in=no`). The user signs in; never enter credentials yourself:
1. `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" login` → prints `LOGIN_URL=<url>` (it drives `agy` in a detached tmux session; with `NO_TMUX`, the user runs `agy` in their own terminal instead).
2. Give the user the full URL as a clickable link and ask them to open it with their Google account, accept, and paste back the code the page shows. Mention the "share interactions to improve Antigravity" setting so they can review it; don't decide it for them.
3. `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" code '<code>'` → `signed_in=yes`. A wrong or expired code: run `login` again for a new link.
4. The sign-in grants a long-lived Google refresh token. In ephemeral cloud sessions it is lost with the container but the grant stays in the Google account until revoked; suggest `/agy-logout` when they're done.
- Don't use `agy --remote-agent` or `agy remote-control`. Only `agy -p` is needed.

## Step 1: review
1. Finish the changes first.
2. From the repo root: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-council-review" -c "<goal of the change>"` (optional after `--`: git diff args, e.g. `-- main...HEAD`).
3. Read `structured_output` (verdict, summary, findings); fall back to `response`.
4. Triage: verify every finding against the code before accepting; Gemini can be wrong. Fix real ones, tell the user which you rejected and why.
5. Max 2 rounds; if still disputed, summarize for the user to decide.

## Notes
- Read-only (`agy --mode plan`); never `--dangerously-skip-permissions`.
- The diff is sent to Google: no sensitive/school data without the user's OK. An empty `.noagy` in the repo root excludes it.
- Model/effort are chosen automatically, Gemini quota pool only, never xhigh/max: small diff → `hydrogen-low`; ≥120 lines → `carbon-medium`; ≥600 lines or sensitive code (eval, exec, auth, sql, tokens) → `neon-high`. Low quota (5h <30% or weekly <15%) → `hydrogen-low`; (5h <10% or weekly <5%) → skip the review. New Gemini models from `agy models` are used if the chosen family is missing.
- Env: `AGY_TIMEOUT` (300 s), `AGY_MIN_LINES` (40), `AGY_MAX_ROUNDS` (2), `AGY_OFF=1`, `AGY_MODEL`, `AGY_FAMILY`, `AGY_MIN_QUOTA`, `AGY_DRYRUN=1` (print chosen model only).
