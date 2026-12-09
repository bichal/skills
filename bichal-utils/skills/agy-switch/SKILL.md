---
name: agy-switch
description: Switch the Google account used by the Antigravity CLI (agy) for /agy and /agy-council - sign out of the current account and sign in with another one. "gemini" is an alias for agy. Use when the user says "switch agy account", "change gemini account", "change google account", "use another account for agy/gemini", "agy switch", or the current account has run out of quota.
---

# agy switch: change Google account

1. Ask with **AskUserQuestion** whether to revoke the current account's token at Google (Revoke, recommended / Keep it authorized). Revoking is the default; keeping it leaves the old grant alive in that Google account.
2. Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" switch` (add `--keep` to skip revoking). It signs out like `/agy-logout` (without `--purge`), clears the cached quota and model list (they belong to the old account) and starts a new sign-in. It prints `LOGIN_URL=<url>`; with `NO_TMUX` the user runs `agy` in their own terminal instead.
   - Exit 1 with "revoke failed": the old token was kept. Retry, or with the user's OK use `--force`.
3. Give the user the full URL as a clickable link. It opens Google's account chooser: they pick (or add) the other account, accept, and paste back the code the page shows. Never enter credentials yourself.
4. `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-auth" code '<code>'` → `signed_in=yes`. A wrong or expired code: run `agy-auth login` again for a new link.
5. Confirm with `bash "${CLAUDE_PLUGIN_ROOT}/scripts/agy-run" --check` and report that `/agy` and `/agy-council` now use the new account.
