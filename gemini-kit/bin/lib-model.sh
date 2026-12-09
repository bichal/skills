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

# ---- Respaldo por API (sin agy): requiere GEMINI_API_KEY, curl y jq. Solo texto, no edita archivos. ----
use_api() { ! command -v agy >/dev/null 2>&1 && [ -n "${GEMINI_API_KEY:-}" ] && command -v curl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; }
API_BASE="${GEMINI_API_BASE:-https://generativelanguage.googleapis.com/v1beta}"
# pick_api_model EFF → define MODEL (flash-lite si low, flash si no; nunca pro salvo COUNCIL_MODEL). 10 si falla el listado.
pick_api_model() {
  local EFF="$1" list pat
  [ -n "${COUNCIL_MODEL:-}" ] && { MODEL="$COUNCIL_MODEL"; return 0; }
  list=$(curl -fsS --max-time 30 -H "x-goog-api-key: $GEMINI_API_KEY" "$API_BASE/models?pageSize=200" 2>/dev/null \
    | jq -r '.models[]? | select(.supportedGenerationMethods|index("generateContent")) | .name | sub("^models/";"")')
  [ -z "$list" ] && { echo "API Gemini: no se pudo listar modelos (¿clave válida?)" >&2; return 10; }
  [ "$EFF" = low ] && pat='^gemini-[0-9.]+-flash-lite$' || pat='^gemini-[0-9.]+-flash$'
  MODEL=$(grep -E "$pat" <<<"$list" | sort -V | tail -1)
  [ -z "$MODEL" ] && MODEL=$(grep -E '^gemini-[0-9.]+-flash(-lite)?$' <<<"$list" | sort -V | tail -1)
  [ -z "$MODEL" ] && { echo "API Gemini: sin modelo flash disponible" >&2; return 11; }
  return 0
}
# api_generate PROMPT [SCHEMA_FILE] → imprime JSON estilo agy: {status,response,structured_output?,api_mode}
api_generate() {
  local prompt="$1" schema="${2:-}" body resp code text
  [ -n "$schema" ] && prompt="$prompt

Responde SOLO con un objeto JSON que cumpla este esquema:
$(cat "$schema")"
  body=$(jq -n --arg p "$prompt" --argjson j "$([ -n "$schema" ] && echo true || echo false)" \
    '{contents:[{parts:[{text:$p}]}]} + (if $j then {generationConfig:{responseMimeType:"application/json"}} else {} end)')
  resp=$(curl -sS --max-time "${COUNCIL_TIMEOUT:-300}" -w '\n%{http_code}' -H "x-goog-api-key: $GEMINI_API_KEY" \
    -H 'Content-Type: application/json' -d "$body" "$API_BASE/models/$MODEL:generateContent" 2>&1)
  code=${resp##*$'\n'}; resp=${resp%$'\n'*}
  if [ "$code" = 429 ]; then echo "Omitido: cuota de la API de Gemini agotada (429)" >&2; return 10; fi
  if [ "$code" != 200 ]; then echo "API Gemini: HTTP $code $(jq -r '.error.message // empty' <<<"$resp" 2>/dev/null)" >&2; return 11; fi
  text=$(jq -r '[.candidates[0].content.parts[]?.text] | join("")' <<<"$resp")
  [ -z "$text" ] && { echo "API Gemini: respuesta vacía" >&2; return 11; }
  jq -n --arg t "$text" '{status:"SUCCESS",api_mode:true,response:$t,structured_output:($t|try fromjson catch null)}'
}
