# explore

A read-only search agent, `Explore`, meant to replace the default search agent:
- **Model:** `haiku` (the latest Haiku, currently 5.5).
- **Adaptive effort:** no fixed `effort` setting; the agent picks quick / medium / very thorough from the task and escalates on its own when a search comes up empty. You can still ask for a breadth explicitly.
- **Deep visual analysis:** images, screenshots, diagrams, PDFs and notebooks via `Read`, with verbatim text transcription and comparison across images.
- **Read-only:** tools are `Read, Glob, Grep, Bash, WebFetch, WebSearch` (no `Edit`/`Write`). Bash is restricted to read-only commands by instruction, not by permissions.

## Install
- **Plugin (recommended):** `/plugin marketplace add bichal/skills` then `/plugin install explore@bichal-skills`.
- **Manual:** copy `agents/Explore.md` to `~/.claude/agents/`.
- **Cloud:** add `bichal/skills` at [claude.ai/customize/plugins](https://claude.ai/customize/plugins), enable `explore`, start a new session.

## Use
Mention it by name: "use Explore to find …", "ask Explore what this screenshot shows".

## Notes
- Plugin agents are namespaced, so the full name is `explore:Explore`. Whether it takes over from the built-in `Explore` agent when the main agent searches on its own (without being named) is untested; the manual install as a user-level agent is the most likely to shadow the built-in one.
