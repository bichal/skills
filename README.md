# skills

Personal Claude Code plugin marketplace.

## Use on any machine (once)
```
/plugin marketplace add bichal/skills
/plugin install bichal-utils@bichal-skills
```
Update: `/plugin marketplace update bichal-skills`.

Previously `gemini-kit` and `explore` were separate plugins; both are now `bichal-utils`. If you had them installed, uninstall them and install `bichal-utils`.

| Plugin | What it does |
|---|---|
| [`bichal-utils/`](bichal-utils/) | `/gemini <task>` delegates a task to Gemini (Antigravity CLI); `/council` has Gemini review Claude's code, with an automatic `Stop` hook; `Explore` agent: read-only search on Haiku with adaptive depth and deep image, PDF and notebook analysis. |

## Cloud sessions
In an Anthropic-hosted Claude Code environment, a session does **not** load marketplaces declared in a repo's `.claude/settings.json` nor plugins installed on your machine ([what carries over](https://code.claude.com/docs/en/cloud-environments.md#what-carries-over-from-your-setup)). Cloud plugins are added to your **claude.ai account**: open [claude.ai/customize/plugins](https://claude.ai/customize/plugins), add `bichal/skills`, enable `bichal-utils`, then start a **new** session. After that, `agy` is installed and logged in via URL + code (see `bichal-utils/README.md`). Only checked against the docs, not in a real cloud session.

License: MIT.
