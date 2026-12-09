# bichal-utils

Personal utilities in one plugin: two Gemini skills and the `Explore` search agent.

## Gemini skills
Two skills on top of the Antigravity CLI (`agy`):
- **`/gemini <task>`**: delegates the task to Gemini (read-only or edit mode, never runs commands).
- **`/council`**: Gemini reviews Claude's code. A `Stop` hook runs it automatically when the diff is ≥ 40 lines.

Model and effort are chosen by diff size/risk, never `xhigh`/`max`, Gemini quota pool only, respecting quota (`agy usage`).

### Install
- **Plugin (recommended):** `/plugin marketplace add bichal/skills` then `/plugin install bichal-utils@bichal-skills`. The hook is included; don't also register it in `settings.json` (it would run twice).
- **Manual, Linux/macOS/Git Bash/WSL:** `bash install.sh` (needs `git`, `jq`; `bash` because GitHub web upload drops the executable bit).
- **Manual, native Windows:** `powershell -ExecutionPolicy Bypass -File install.ps1` (council only; untested on real Windows).

If `agy` is missing, Claude asks before installing it. Login is done by you via URL + one-time code.

### Settings (env vars)
`COUNCIL_OFF=1`, `COUNCIL_MIN_LINES`, `COUNCIL_MAX_ROUNDS`, `COUNCIL_TIMEOUT`, `COUNCIL_MODEL`, `COUNCIL_FAMILY`, `COUNCIL_MIN_QUOTA`, `COUNCIL_DRYRUN=1`. Exclude a repo: empty `.nocouncil` file in its root.

### Notes
- Each review sends the diff to Google: don't use it with sensitive data.
- Wrapping `agy` in a third-party agent is a gray area in Antigravity's terms: check section 6.
- Cloud: `agy` installs with the official command and logs in by URL + code; the token lasts only for the session in ephemeral environments (revoke: Google account → Security → Third-party access → Antigravity). `agy --remote-agent` has no `-p` support and may be disabled; not needed here. The npm/pip packages named `agy` are **not** this CLI.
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
