---
name: agy-council
description: Request an independent Gemini review of a code diff using the Antigravity CLI. Use when the user asks for an agy council or Gemini code review.
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy council

## Setup
Check with `bash "$BICHAL_PLUGIN_ROOT/scripts/agy-council-review" --check` after resolving the plugin root. If agy is missing, ask the user before installing. The bundled `scripts/agy-auth install` downloads and runs the official installer. If signed out, guide the user to run `agy` interactively and sign in with Google. The optional `agy-auth login` flow requires tmux. Never request passwords or expose tokens.

## Review
1. Confirm the user authorizes sending the diff to Google and inspect it for secrets. Exclude sensitive data and respect a `.noagy` marker in the repository.
2. From the project root run `bash "$BICHAL_PLUGIN_ROOT/scripts/agy-council-review" -c "<goal>"`. The script includes tracked changes and new text files. For an explicit comparison pass `-- <git diff arguments>`.
3. Read the JSON response and independently verify each finding. Fix valid issues when authorized. Limit repeat reviews to two rounds.

This skill is invoked explicitly. The Claude Stop hook is not installed by the Codex plugin.
