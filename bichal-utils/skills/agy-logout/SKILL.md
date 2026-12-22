---
name: agy-logout
description: Sign out of the Antigravity CLI (agy) used by /agy and /agy-council - revoke the Google token, delete local credentials and optionally clear history, logs and caches. "gemini" is an alias for agy. Use when the user says "agy logout", "gemini logout", "sign out of gemini/agy", "revoke the token", "clean up agy/gemini", or is done using agy in a cloud session.
---

# agy logout

1. Ask with **AskUserQuestion** whether to also clear history, logs and caches (Sign out only / Sign out and clear everything).
2. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" logout` (add `--purge` to clear everything). It:
   - revokes the refresh token at Google (`https://oauth2.googleapis.com/revoke`), so the grant is dead, not just forgotten locally;
   - deletes `~/.gemini/antigravity-cli/antigravity-oauth-token*` (the name depends on the agy version) and `~/.config/antigravity/credential-user-scope`;
   - with `--purge`: also conversations, logs, crash dumps and the `agy`/agy-council caches. The `agy` binary stays installed.
3. Read the output `signed_in=no revoked=<yes|already|none>`:
   - `revoked=yes`: done.
   - `revoked=already`: Google no longer accepted the token (revoked before); the local copy is deleted.
   - `revoked=none`: there was no token (already signed out).
   - Exit 1 with "revoke failed": the token file was kept. Retry later; if it keeps failing, ask the user, then run with `--force` to delete it anyway and tell them to remove access by hand: Google account → Security → Third-party access → Antigravity.
4. Report what was removed. To use `/agy` or `/agy-council` again, a new sign-in is needed.
