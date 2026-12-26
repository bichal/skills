# skills

## Codex

Add the GitHub marketplace with `codex plugin marketplace add bichal/skills`, then install **Bichal Utils** from the plugin browser (`bichal-utils@bichal-skills`). See [Codex setup and requirements](codex/bichal-utils/README.md). The Claude Code marketplace remains available below.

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
| [`bichal-utils/`](bichal-utils/) | `/agy <task>` delegates a task to the Antigravity CLI (`agy`); `/agy-council` has agy review Claude's code, with an automatic `Stop` hook; `/agy-switch` changes the Google account; `/agy-logout` revokes and clears the sign-in; `/colab` runs code on Google Colab runtimes; `Explore` agent: read-only search on Haiku with adaptive depth and deep image, PDF and notebook analysis. |

## Cloud sessions
In an Anthropic-hosted Claude Code environment, a session does **not** load marketplaces declared in a repo's `.claude/settings.json` nor plugins installed on your machine ([what carries over](https://code.claude.com/docs/en/cloud-environments.md#what-carries-over-from-your-setup)). Cloud plugins are added to your **claude.ai account**: open [claude.ai/customize/plugins](https://claude.ai/customize/plugins), add `bichal/skills`, enable `bichal-utils`, then start a **new** session. The first `/agy` or `/agy-council` installs `agy` and gives you a Google sign-in link; paste the code back in the chat (see `bichal-utils/README.md`).

License: MIT.
