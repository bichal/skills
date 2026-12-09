---
name: council
description: Pide a Gemini (Antigravity CLI) una revisión independiente del código que Claude acaba de escribir. Úsalo cuando el usuario diga "council", "que lo revise Gemini" o pida una segunda opinión sobre cambios, y cuando el hook council-auto avise de que faltan dependencias.
---

# Council: Claude programa, Gemini revisa

## Paso 0: elegir variante y comprobar dependencias
**Respaldo por API (p. ej. en la nube, sin `agy`):** si existe la variable `GEMINI_API_KEY` (clave de Google AI Studio, guardada como secreto del entorno, nunca en el repo ni en el chat), `council-review` usa la API de Gemini por `curl` + `jq` y `--check` muestra `backend=api missing=none`: en ese caso **no hay que instalar `agy` ni preguntar**. La cuota de la API es otra (se omite la revisión ante un 429) y el diff se envía a Google bajo las condiciones de la API gratuita.

Hay dos variantes con el mismo comportamiento (misma skill, mismo esquema `review.schema.json`):
- **Nativa de Windows (preferida allí):** `council-review.ps1` y `council-auto.ps1` en `~/.local/bin` (PowerShell 5.1+ o 7; no necesita Git Bash, `jq` ni `timeout`). Compruébala con `powershell -NoProfile -File "$HOME/.local/bin/council-review.ps1" -Check`.
- **Bash (Linux, macOS, Git Bash, WSL):** `bash "${CLAUDE_PLUGIN_ROOT}/bin/council-review"` y `council-auto` (necesitan `agy`, `git` y, el hook, `jq`).
Elige la nativa si el sistema es Windows y el hook/Bash tool no corre en Git Bash ni WSL; si hay Git Bash o WSL y el usuario lo prefiere, la de bash. En caso de duda, pregunta con AskUserQuestion.

**Instalado como plugin** (`/plugin install gemini-kit@bichal-skills`): el hook `Stop` y los scripts ya vienen incluidos en `${CLAUDE_PLUGIN_ROOT}`; no hay que registrar nada. Si `${CLAUDE_PLUGIN_ROOT}` aparece vacío, usa la instalación manual (`council/install.sh`). El hook del plugin usa bash (en Windows, Git Bash, que Claude Code ya requiere).

Instalación manual: hook `Stop` en `~/.claude/settings.json` (fusiona con lo existente, no pises otros hooks):
- Bash: `{"type":"command","command":"council-auto","timeout":300}`
- Nativa Windows: `{"type":"command","command":"powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"$env:USERPROFILE\\.local\\bin\\council-auto.ps1\"","timeout":300}`

Ejecuta `bash "${CLAUDE_PLUGIN_ROOT}/bin/council-review" --check` (o `council-review.ps1 -Check` en la variante nativa). Imprime `os=<sistema> missing=<lista|none>`.
- `missing=none` → pasa al paso 1.
- Si el comando mismo no existe, o falta algo (`agy`, `git`, `jq`, `timeout`):
  1. NO instales nada todavía. Pregunta con **AskUserQuestion**: "Council necesita instalar <lo que falta>. ¿Lo instalo?" (opciones: "Sí, instalar" / "No, ahora no").
  2. **No** → `mkdir -p ~/.cache/council && touch ~/.cache/council/declined` (el hook deja de avisar), di que el council queda desactivado y sigue sin él.
  3. **Sí** → muestra al usuario el comando exacto y su fuente, y espera su confirmación explícita antes de ejecutarlo (es descarga y ejecución de un script).
     Comandos oficiales de Antigravity CLI (confirma que siguen vigentes en https://antigravity.google/docs/cli/install):
     - Linux/macOS: `curl -fsSL https://antigravity.google/cli/install.sh | bash` (instala en `~/.local/bin/agy`)
     - Windows PowerShell: `irm https://antigravity.google/cli/install.ps1 | iex`
     - Windows CMD: `curl -fsSL https://antigravity.google/cli/install.cmd -o install.cmd && install.cmd && del install.cmd`
     Para `jq`/`git`/`timeout`: usa el gestor del sistema (apt, brew, winget) y pide también confirmación.
  4. Tras instalar: `rm -f ~/.cache/council/declined`, comprueba `agy --version`. El **primer login lo hace el usuario** en una sesión interactiva de `agy` (yo no introduzco credenciales).

## Paso 1: revisar
1. Termina primero los cambios. No lances la revisión con trabajo a medias.
2. Desde la raíz del repo: `bash "${CLAUDE_PLUGIN_ROOT}/bin/council-review" -c "<qué se quería lograr>"`
   (opcional tras `--`: argumentos de git diff, p. ej. `-- main...HEAD`).
3. Lee `structured_output` del JSON (verdict, summary, findings). Si falta, mira `response`.
4. Triaje propio: verifica cada hallazgo contra el código antes de aceptarlo. Gemini puede equivocarse.
   Corrige los reales y explica al usuario cuáles descartaste y por qué.
5. Máximo 2 rondas. Si sigue habiendo desacuerdo, resúmelo al usuario y que decida.

## Notas
- Usa `agy --mode plan` (solo lectura) y nunca `--dangerously-skip-permissions`.
- Envía el diff a Google: no lo uses con datos sensibles o del centro sin permiso del usuario. `.nocouncil` en la raíz excluye un repo.
- En la variante nativa el prompt viaja como argumento (`agy -p` no lee stdin): el diff se trunca a ~20 KB por el límite de línea de comandos de Windows. Si `agy` fuese un `.cmd`/`.bat` en lugar de `.exe`, avisa al usuario: el script lanza el ejecutable directamente.
- `COUNCIL_TIMEOUT` (s, def. 300), `COUNCIL_MIN_LINES` (def. 40), `COUNCIL_MAX_ROUNDS` (def. 2), `COUNCIL_OFF=1` apaga el hook.
- **Modelo y esfuerzo automáticos** (solo bolsa Gemini; nunca xhigh/max ni modelos Claude/GPT, que no serían un revisor independiente): diff pequeño → `hydrogen-low`; ≥120 líneas → `carbon-medium`; ≥600 líneas o código sensible (eval, exec, auth, sql, tokens…) → `neon-high`. Con cuota baja (5 h <30 % o semana <15 %) baja a `hydrogen-low`; con 5 h <10 % o semana <5 % omite la revisión. Si aparecen modelos Gemini nuevos en `agy models`, se usan cuando la familia elegida no existe. Ajustes: `COUNCIL_MODEL`, `COUNCIL_FAMILY`, `COUNCIL_MIN_QUOTA`, `COUNCIL_DRYRUN=1` (solo muestra el modelo elegido).
