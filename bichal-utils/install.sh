#!/usr/bin/env bash
# Manual install of bichal-utils (without the plugin system) on Linux/macOS/Git Bash/WSL. Idempotent.
# Copies the plugin to ~/.local/share/bichal-utils, the skills to ~/.claude/skills, the Explore agent to
# ~/.claude/agents, and registers the Stop hook. Skills get ${CLAUDE_PLUGIN_ROOT} replaced by the install path.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/share/bichal-utils"; CL="$HOME/.claude"; ST="$CL/settings.json"
HOOK="bash \"$DEST/scripts/agy-council-auto\""

mkdir -p "$DEST/scripts" "$DEST/share" "$CL/skills" "$CL/agents"
# Remove names from before the agy rename (2.x).
rm -rf "$CL/skills/council" "$CL/skills/gemini-logout"
rm -f "$DEST/scripts/gemini-run" "$DEST/scripts/council-auto" "$DEST/scripts/council-review" "$DEST/scripts/lib-model.sh" \
  "$DEST/scripts/council-auto.ps1" "$DEST/scripts/council-review.ps1" "$DEST/share/review.schema.json"
install -m 755 "$SRC"/scripts/agy-auth "$SRC"/scripts/agy-council-review "$SRC"/scripts/agy-council-auto \
  "$SRC"/scripts/agy-run "$SRC"/scripts/agy-sfx "$SRC"/scripts/agy-lib.sh "$DEST/scripts/"
cp "$SRC"/scripts/*.ps1 "$DEST/scripts/"
cp "$SRC"/share/agy-review.schema.json "$DEST/share/"
for s in agy gemini agy-council agy-logout agy-switch agy-image-review agy-image-gen agy-image-edit agy-sfx agy-orchestrate colab; do
  mkdir -p "$CL/skills/$s"
  sed "s|\${CLAUDE_PLUGIN_ROOT}|$DEST|g" "$SRC/skills/$s/SKILL.md" > "$CL/skills/$s/SKILL.md"
  [ "$s" != colab ] || cp "$SRC/skills/$s/colab.sh" "$CL/skills/$s/"
done
cp "$SRC"/agents/Explore.md "$SRC"/agents/agy-explore.md "$SRC"/agents/agy-browser.md "$CL/agents/"
echo "Installed to $DEST; skills agy, gemini (alias), agy-council, agy-logout, agy-switch, agy-image-review, agy-image-gen, agy-image-edit, agy-sfx, agy-orchestrate, colab; agents Explore, agy-explore, agy-browser."

[ -f "$ST" ] || echo '{}' > "$ST"
if command -v jq >/dev/null; then
  cp "$ST" "$ST.bak"
  # Drops any previous council hook (old names, bare command on PATH) and adds the current one.
  jq --arg c "$HOOK" '.hooks.Stop = ([(.hooks.Stop // [])[] | select(([.hooks[]?.command | select(type=="string" and test("council-auto"))] | length) == 0)]
      + [{"hooks":[{"type":"command","command":$c,"timeout":300,"statusMessage":"agy council: review..."}]}])' \
    "$ST.bak" > "$ST.tmp" && mv "$ST.tmp" "$ST" && chmod 600 "$ST"
  echo "Stop hook added to $ST (backup: $ST.bak)."
else
  echo "jq missing: add by hand to $ST -> hooks.Stop: {\"hooks\":[{\"type\":\"command\",\"command\":\"$HOOK\",\"timeout\":300}]}"
fi
command -v agy >/dev/null || [ -x "$HOME/.local/bin/agy" ] || echo "agy (Antigravity CLI) missing: /agy or /agy-council will offer to install it."
for c in jq git; do command -v $c >/dev/null || echo "$c missing."; done
