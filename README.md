# skills

Personal Claude Code plugin marketplace.

## Use on any machine (once)
```
/plugin marketplace add bichal/skills
/plugin install gemini-kit@bichal-skills
```
Update: `/plugin marketplace update bichal-skills`.

| Plugin | What it does |
|---|---|
| [`gemini-kit/`](gemini-kit/) | `/gemini <task>` delegates a task to Gemini (Antigravity CLI); `/council` has Gemini review Claude's code, with an automatic `Stop` hook. |

## Cloud sessions
In an Anthropic-hosted Claude Code environment, a session does **not** load marketplaces declared in a repo's `.claude/settings.json` nor plugins installed on your machine ([what carries over](https://code.claude.com/docs/en/cloud-environments.md#what-carries-over-from-your-setup)). Cloud plugins are added to your **claude.ai account**: open [claude.ai/customize/plugins](https://claude.ai/customize/plugins), add `bichal/skills`, enable `gemini-kit`, then start a **new** session. After that, `agy` is installed and logged in via URL + code (see `gemini-kit/README.md`). Only checked against the docs, not in a real cloud session.

License: MIT.
