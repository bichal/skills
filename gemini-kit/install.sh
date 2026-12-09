#!/usr/bin/env bash
# Instala council (Claude programa, Gemini revisa) en Linux/macOS/Git Bash/WSL. Idempotente.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"; SHARE="$HOME/.local/share/council"; SK="$HOME/.claude/skills/council"; ST="$HOME/.claude/settings.json"
mkdir -p "$BIN" "$SHARE" "$SK" "$HOME/.claude/skills/gemini"
install -m 755 "$SRC"/bin/council-review "$SRC"/bin/council-auto "$SRC"/bin/gemini-run "$SRC"/bin/lib-model.sh "$BIN"/
cp "$SRC"/bin/*.ps1 "$BIN"/
cp "$SRC"/share/review.schema.json "$SHARE"/
cp "$SRC"/skills/council/SKILL.md "$SK"/
cp "$SRC"/skills/gemini/SKILL.md "$HOME/.claude/skills/gemini"/
echo "Scripts, esquema y skill instalados."
case ":$PATH:" in *":$BIN:"*) ;; *) echo "AVISO: añade $BIN a tu PATH." ;; esac
[ -f "$ST" ] || echo '{}' > "$ST"
if grep -q 'council-auto' "$ST"; then echo "Hook Stop ya registrado."
elif command -v jq >/dev/null; then
  cp "$ST" "$ST.bak"
  jq '.hooks.Stop = ((.hooks.Stop // []) + [{"hooks":[{"type":"command","command":"council-auto","timeout":300,"statusMessage":"Council: revisión con Gemini..."}]}])' "$ST.bak" > "$ST.tmp" && mv "$ST.tmp" "$ST" && chmod 600 "$ST"
  echo "Hook Stop añadido a $ST (copia: $ST.bak)."
else
  echo "Falta jq: añade a mano a $ST -> hooks.Stop: {\"hooks\":[{\"type\":\"command\",\"command\":\"council-auto\",\"timeout\":300}]}"
fi
command -v agy >/dev/null || echo "Falta agy (Antigravity CLI): al usar council, Claude te preguntará si instalarlo."
for c in jq git; do command -v $c >/dev/null || echo "Falta $c."; done
