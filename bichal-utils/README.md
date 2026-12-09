# bichal-utils

Personal utilities in one plugin: four `agy` skills and the `Explore` search agent.

## agy skills
Five skills on top of the Antigravity CLI (`agy`; the models behind it are Gemini):
- **`/agy <task>`**: delegates the task to agy (read-only or edit mode, never runs commands).
- **`/gemini <task>`**: alias of `/agy`.
- **`/agy-council`**: agy reviews Claude's code. A `Stop` hook runs it automatically when the diff is ≥ 40 lines.
- **`/agy-switch`**: changes the Google account: signs out (revoking the old token), clears the per-account caches and signs in again through Google's account chooser.
- **`/agy-logout`**: revokes the Google token, deletes the local credentials and, optionally, history, logs and caches.

Model and effort are chosen by diff size/risk, never `xhigh`/`max`, Gemini quota pool only, respecting quota (`agy usage`).

**Alias:** mentioning "gemini" is the same as mentioning agy (`/gemini` is a real alias of `/agy`; the other skills match by wording only): "use gemini to…", "gemini logout" or "change gemini account" trigger the matching skill.

### Install
- **Plugin (recommended):** `/plugin marketplace add bichal/skills` then `/plugin install bichal-utils@bichal-skills`. The hook is included; don't also register it in `settings.json` (it would run twice).
- **Manual, Linux/macOS/Git Bash/WSL:** `bash install.sh` (needs `git`, `jq`; `bash` because GitHub web upload drops the executable bit). Copies everything to `~/.local/share/bichal-utils`, the five skills to `~/.claude/skills`, Explore to `~/.claude/agents`, and registers the Stop hook (replacing one from an older install).
- **Manual, native Windows:** `powershell -ExecutionPolicy Bypass -File install.ps1` (agy-council only; untested on real Windows).

Install and sign-in go through `scripts/agy-auth` (`status`, `install`, `login`, `code <code>`, `switch [--keep] [--force]`, `logout [--purge] [--force]`):
- **Install:** in cloud sessions `agy` is installed without asking (also by the hook); on your own machine Claude asks first.
- **Sign-in:** `agy-auth login` drives `agy` in a detached `tmux` session and prints the Google link; you open it, accept, and paste the code back in the chat. No terminal needed. Without `tmux`, run `agy` yourself.
- **Logout:** `/agy-logout` revokes the refresh token at Google (`oauth2.googleapis.com/revoke`) and deletes `~/.gemini/antigravity-cli/antigravity-oauth-token`; if revoking fails the token is kept so it can be retried (`--force` deletes it anyway). `--purge` also clears history, logs and caches. It never touches other running `agy` processes.

The sign-in grants a long-lived refresh token (valid until revoked or unused for ~6 months). In an ephemeral cloud session the file disappears with the container, but the grant stays in your Google account until revoked: run `/agy-logout` when you're done.

### Upgrading from 2.x
Skills, scripts and settings were renamed: `/gemini` → `/agy`, `/council` → `/agy-council`, `/gemini-logout` → `/agy-logout`; `.nocouncil` → `.noagy`; cache `~/.cache/council` → `~/.cache/agy`; env vars `COUNCIL_*` → `AGY_*` (`AGY_MIN_LINES`, `AGY_MAX_ROUNDS`, `AGY_OFF`, `AGY_TIMEOUT`, `AGY_MODEL`, `AGY_FAMILY`, `AGY_MIN_QUOTA`, `AGY_DRYRUN`). Re-run `install.sh` for a manual install; it removes the old skills and hook.

### Settings (env vars)
`AGY_OFF=1`, `AGY_MIN_LINES`, `AGY_MAX_ROUNDS`, `AGY_TIMEOUT`, `AGY_MODEL`, `AGY_FAMILY`, `AGY_MIN_QUOTA`, `AGY_DRYRUN=1`. Exclude a repo: empty `.noagy` file in its root.

### Notes
- Each review sends the diff to Google: don't use it with sensitive data.
- Wrapping `agy` in a third-party agent is a gray area in Antigravity's terms: check section 6.
- Cloud: tested in a real cloud session (install, sign-in by link + code, logout with revoke). Manual revoke: Google account → Security → Third-party access → Antigravity. `agy --remote-agent` has no `-p` support and may be disabled; not needed here. The npm/pip packages named `agy` are **not** this CLI.
- The hook/review covers tracked changes plus new untracked text files (not binaries, not files > 200 KB; `.gitignore` respected); it also works in a repo with no commits.
- Tested on Linux only.

## Explore agent
A read-only search agent (`agents/Explore.md`), meant to replace the default search agent:
- **Model:** `haiku` (the latest Haiku, currently 5.5).
- **Adaptive effort:** no fixed `effort` setting; the agent picks quick / medium / very thorough from the task and escalates on its own when a search comes up empty. You can still ask for a breadth explicitly.
- **Deep visual analysis:** images, screenshots, diagrams, PDFs and notebooks via `Read`, with verbatim text transcription and comparison across images.
- **Read-only:** tools are `Read, Glob, Grep, Bash, WebFetch, WebSearch` (no `Edit`/`Write`). Bash is restricted to read-only commands by instruction, not by permissions.

Use it by name: "use Explore to find …", "ask Explore what this screenshot shows". Without the plugin, copy `agents/Explore.md` to `~/.claude/agents/`.

Plugin agents are namespaced, so the full name is `bichal-utils:Explore`. Whether it takes over from the built-in `Explore` agent when the main agent searches on its own (without being named) is untested; the manual user-level install is the most likely to shadow the built-in one.
