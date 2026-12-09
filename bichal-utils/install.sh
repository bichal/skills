#!/usr/bin/env bash
# Manual install of bichal-utils (without the plugin system) on Linux/macOS/Git Bash/WSL. Idempotent.
# Copies the plugin to ~/.local/share/bichal-utils, the skills to ~/.claude/skills, the Explore agent to
# ~/.claude/agents, and registers the Stop hook. Skills get ${CLAUDE_PLUGIN_ROOT} replaced by the install path.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/share/bichal-utils"; CL="$HOME/.claude"; ST="$CL/settings.json"
HOOK="bash \"$DEST/scripts/council-auto\""

mkdir -p "$DEST/scripts" "$DEST/share" "$CL/skills" "$CL/agents"
install -m 755 "$SRC"/scripts/agy-auth "$SRC"/scripts/council-review "$SRC"/scripts/council-auto \
  "$SRC"/scripts/gemini-run "$SRC"/scripts/lib-model.sh "$DEST/scripts/"
cp "$SRC"/scripts/*.ps1 "$DEST/scripts/"
cp "$SRC"/share/review.schema.json "$DEST/share/"
for s in council gemini gemini-logout; do
  mkdir -p "$CL/skills/$s"
  sed "s|\${CLAUDE_PLUGIN_ROOT}|$DEST|g" "$SRC/skills/$s/SKILL.md" > "$CL/skills/$s/SKILL.md"
done
cp "$SRC"/agents/Explore.md "$CL/agents/"
echo "Installed to $DEST; skills council, gemini, gemini-logout; agent Explore."

[ -f "$ST" ] || echo '{}' > "$ST"
if grep -qF "$DEST/scripts/council-auto" "$ST"; then echo "Stop hook already registered."
elif command -v jq >/dev/null; then
  cp "$ST" "$ST.bak"
  # Drops a hook from an older install (bare `council-auto` on PATH) and adds the current one.
  jq --arg c "$HOOK" '.hooks.Stop = ([(.hooks.Stop // [])[] | select(([.hooks[]?.command] | index("council-auto")) | not)]
      + [{"hooks":[{"type":"command","command":$c,"timeout":300,"statusMessage":"Council: Gemini review..."}]}])' \
    "$ST.bak" > "$ST.tmp" && mv "$ST.tmp" "$ST" && chmod 600 "$ST"
  echo "Stop hook added to $ST (backup: $ST.bak)."
else
  echo "jq missing: add by hand to $ST -> hooks.Stop: {\"hooks\":[{\"type\":\"command\",\"command\":\"$HOOK\",\"timeout\":300}]}"
fi
command -v agy >/dev/null || [ -x "$HOME/.local/bin/agy" ] || echo "agy (Antigravity CLI) missing: /gemini or /council will offer to install it."
for c in jq git; do command -v $c >/dev/null || echo "$c missing."; done
