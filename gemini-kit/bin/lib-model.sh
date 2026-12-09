# lib-model.sh — selección eficiente de modelo Gemini (se carga con `source`). Nunca xhigh/max, solo bolsa Gemini.
# pick_model EFF FAM  → define MODEL, Q5, QW. Retorna 0 ok, 10 cuota agotada (omitir), 11 sin modelo adecuado.
pick_model() {
  local EFF="$1" FAM="$2" STATE="$HOME/.cache/council" USAGE MF OK c e
  mkdir -p "$STATE"
  [ -n "${COUNCIL_FAMILY:-}" ] && FAM="$COUNCIL_FAMILY"
  USAGE=$(agy usage 2>/dev/null </dev/null)
  _q(){ awk -F'\t' -v k="$1" '$1=="Gemini Models" && index($2,k){gsub(/%/,"",$3);print $3+0;exit}' <<<"$USAGE"; }
  Q5=$(_q "Five Hour"); QW=$(_q "Weekly"); Q5=${Q5:-100}; QW=${QW:-100}
  if [ "$Q5" -lt "${COUNCIL_MIN_QUOTA:-10}" ] || [ "$QW" -lt 5 ]; then
    echo "Omitido: cuota Gemini baja (5h=${Q5}%, semana=${QW}%)" >&2; return 10; fi
  if [ "$Q5" -lt 30 ] || [ "$QW" -lt 15 ]; then EFF=low; FAM=hydrogen; fi
  MF="$STATE/models.txt"
  if [ ! -s "$MF" ] || [ -n "$(find "$MF" -mmin +360 2>/dev/null)" ]; then
    agy models 2>/dev/null </dev/null | cut -f1 | grep -E '^gemini-' > "$MF.tmp" && mv "$MF.tmp" "$MF"; fi
  OK=$(grep -E '^gemini-[0-9]+(\.[0-9]+)?-[a-z0-9]+-(low|medium|high)$' "$MF" 2>/dev/null)
  MODEL="${COUNCIL_MODEL:-}"
  if [ -z "$MODEL" ]; then
    for e in $EFF medium low; do
      c=$(grep -E -- "-${FAM}-${e}$" <<<"$OK" | sort -V | tail -1); [ -n "$c" ] && { MODEL=$c; break; }
    done
    [ -z "$MODEL" ] && MODEL=$(grep -E -- "-${EFF}$" <<<"$OK" | sort -V | tail -1)
  fi
  case "$MODEL" in ""|*xhigh|*max|claude-*|gpt-*) echo "Sin modelo Gemini adecuado" >&2; return 11;; esac
  return 0
}
