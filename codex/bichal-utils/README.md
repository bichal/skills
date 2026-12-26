# Bichal Utils for Codex

Add the GitHub marketplace with `codex plugin marketplace add bichal/skills`, then install **Bichal Utils** from the plugin browser. The plugin identifier is `bichal-utils@bichal-skills`.

Skills include agy delegation, Gemini alias, council review, image generation/editing/review, account switch/logout, orchestration, offline SFX, code exploration, browser testing and Google Colab runtimes (`colab`; installs `gcloud` and `tmux` if missing). Ask Codex to use a skill by name.

## Requirements

Antigravity CLI (`agy`) and a Google sign-in are required for agy workflows. Bash is required for the bundled agy scripts, including Git Bash or WSL on Windows. Python 3 is required for SFX. Browser testing requires an available browser tool or Playwright and its browser. The optional terminal-free login helper requires tmux. The skills ask before installing software or sending private content to Google.

## Differences from Claude

The three Claude agents are exposed as Codex skills. Council review runs on request; the Claude Stop hook is intentionally not registered. Claude's original plugin remains available unchanged. Windows native PowerShell execution of the Bash scripts is unsupported.
