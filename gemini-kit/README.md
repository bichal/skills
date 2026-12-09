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

## En la nube (sin `agy` preinstalado)
Comprobado en una sesión en la nube: `agy` se instala con el comando oficial (la skill pregunta antes) y el login funciona por **URL + código de un solo uso**: abres la URL con tu cuenta de Google y pegas el código; el agente nunca ve tus credenciales. Luego `agy -p` (lo que usan `/gemini` y `/council`) funciona con tu cuota normal.
- El token queda guardado en el contenedor mientras dure la sesión; en entornos efímeros habrá que repetir el login. Para revocarlo: cuenta de Google → Seguridad → Acceso de terceros → Antigravity.
- `agy --remote-agent` no admite `-p` y puede no estar activado en tu cuenta (`cloud conversations are not enabled`); no hace falta para este plugin.
- Al iniciar sesión, revisa la casilla de compartir interacciones para mejorar Antigravity (viene marcada por defecto).
- Los npm/pip llamados `agy` **no** son este CLI.
