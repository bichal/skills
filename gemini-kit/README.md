# gemini-kit

Dos skills sobre Antigravity CLI (`agy`): **`/gemini <tarea>`** delega la tarea a Gemini (modo solo lectura o edición, sin ejecutar comandos); **`/council`** hace que Gemini revise el código de Claude. Skill `/council` + hook `Stop` automático
cuando el diff supera 40 líneas. Elige modelo y esfuerzo según tamaño/riesgo, nunca `xhigh`/`max`,
solo la bolsa Gemini y respetando la cuota (`agy usage`).

## Instalar
**Recomendado (plugin):** `/plugin marketplace add bichal/skills` y `/plugin install gemini-kit@bichal-skills`. El hook va incluido; no lo registres también en `settings.json` o se ejecutaría dos veces.

**Manual (sin plugin):**
- Linux / macOS / Git Bash / WSL: `bash install.sh` (con `bash` porque la subida web de GitHub no conserva el bit ejecutable) (necesita `git`, `jq`; `agy` se instala si aceptas cuando Claude pregunte)
- Windows nativo: `powershell -ExecutionPolicy Bypass -File install.ps1`

Los dos son idempotentes y hacen copia de `~/.claude/settings.json`. Para actualizar: `git pull` y volver a ejecutar.

## Ajustes (variables de entorno)
`COUNCIL_OFF=1`, `COUNCIL_MIN_LINES`, `COUNCIL_MAX_ROUNDS`, `COUNCIL_TIMEOUT`, `COUNCIL_MODEL`,
`COUNCIL_FAMILY`, `COUNCIL_MIN_QUOTA`, `COUNCIL_DRYRUN=1`. Excluir un repo: fichero `.nocouncil` en su raíz.

## Avisos
- Cada revisión envía el diff a Google. No lo uses con datos sensibles.
- Usar `agy` desde un agente de terceros es zona gris en los términos de Antigravity: revisa la Sección 6.
- Probado en Linux. Las versiones `.ps1` (Windows nativo) no se han probado en Windows real.

## Sin `agy` (p. ej. en la nube)
Define `GEMINI_API_KEY` (clave de Google AI Studio) como secreto del entorno. Con `agy` ausente, `gemini-run` y `council-review` usan la API de Gemini por `curl` + `jq`: solo texto (no edita archivos), modelo flash/flash-lite, cuota propia (se omite ante 429). Con la clave gratuita, Google puede usar los datos enviados según sus condiciones. Probado solo contra un servidor simulado, no contra la API real.
