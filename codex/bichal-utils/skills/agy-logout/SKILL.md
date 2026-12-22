---
name: agy-logout
description: Sign out of the Antigravity CLI (agy) used by /agy and /agy-council - revoke the Google token, delete local credentials and optionally clear history, logs and caches. "gemini" is an alias for agy. Use when the user says "agy logout", "gemini logout", "sign out of gemini/agy", "revoke the token", "clean up agy/gemini", or is done using agy in a cloud session.
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy logout

1. Ask with **a question to the user** whether to also clear history, logs and caches (Sign out only / Sign out and clear everything).
2. Run `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-auth" logout` (add `--purge` to clear everything). It:
   - revokes the refresh token at Google (`https://oauth2.googleapis.com/revoke`), so the grant is dead, not just forgotten locally;
   - deletes `~/.gemini/antigravity-cli/antigravity-oauth-token*` (the name depends on the agy version) and `~/.config/antigravity/credential-user-scope`;
   - with `--purge`: also conversations, logs, crash dumps and the `agy`/agy-council caches. The `agy` binary stays installed.
3. Read the output `signed_in=no revoked=<yes|already|none>`:
   - `revoked=yes`: done.
   - `revoked=already`: Google no longer accepted the token (revoked before); the local copy is deleted.
   - `revoked=none`: there was no token (already signed out).
   - Exit 1 with "revoke failed": the token file was kept. Retry later; if it keeps failing, ask the user, then run with `--force` to delete it anyway and tell them to remove access by hand: Google account → Security → Third-party access → Antigravity.
4. Report what was removed. To use `/agy` or `/agy-council` again, a new sign-in is needed.
