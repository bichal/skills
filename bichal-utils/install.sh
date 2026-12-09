#!/usr/bin/env bash
# Instala council (Claude programa, Gemini revisa) en Linux/macOS/Git Bash/WSL. Idempotente.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"; SHARE="$HOME/.local/share/council"; SK="$HOME/.claude/skills/council"; ST="$HOME/.claude/settings.json"
mkdir -p "$BIN" "$SHARE" "$SK" "$HOME/.claude/skills/gemini"
install -m 755 "$SRC"/scripts/council-review "$SRC"/scripts/council-auto "$SRC"/scripts/gemini-run "$SRC"/scripts/lib-model.sh "$BIN"/
cp "$SRC"/scripts/*.ps1 "$BIN"/
cp "$SRC"/share/review.schema.json "$SHARE"/
cp "$SRC"/skills/council/SKILL.md "$SK"/
cp "$SRC"/skills/gemini/SKILL.md "$HOME/.claude/skills/gemini"/
echo "Scripts, schema and skills installed."
case ":$PATH:" in *":$BIN:"*) ;; *) echo "WARNING: add $BIN to your PATH." ;; esac
[ -f "$ST" ] || echo '{}' > "$ST"
if grep -q 'council-auto' "$ST"; then echo "Stop hook already registered."
elif command -v jq >/dev/null; then
  cp "$ST" "$ST.bak"
  jq '.hooks.Stop = ((.hooks.Stop // []) + [{"hooks":[{"type":"command","command":"council-auto","timeout":300,"statusMessage":"Council: Gemini review..."}]}])' "$ST.bak" > "$ST.tmp" && mv "$ST.tmp" "$ST" && chmod 600 "$ST"
  echo "Stop hook added to $ST (backup: $ST.bak)."
else
  echo "jq missing: add by hand to $ST -> hooks.Stop: {\"hooks\":[{\"type\":\"command\",\"command\":\"council-auto\",\"timeout\":300}]}"
fi
command -v agy >/dev/null || echo "agy (Antigravity CLI) missing: Claude will ask whether to install it when you use council."
for c in jq git; do command -v $c >/dev/null || echo "$c missing."; done
