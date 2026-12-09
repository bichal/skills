---
name: council
description: Pide a Gemini (Antigravity CLI) una revisión independiente del código que Claude acaba de escribir. Úsalo cuando el usuario diga "council", "que lo revise Gemini" o pida una segunda opinión sobre cambios, y cuando el hook council-auto avise de que faltan dependencias.
---

# Council: Claude programa, Gemini revisa

## Paso 0: elegir variante y comprobar dependencias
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
  4. Tras instalar: `rm -f ~/.cache/council/declined`, comprueba `agy --version`. **Instala solo el CLI oficial** con los comandos de arriba (el script verifica el SHA512 del binario): los paquetes `agy` de npm y pip **no** son este CLI, no los uses.
  5. **Login (local o nube):** lo hace el usuario. Pídele que ejecute `agy` en un terminal: muestra una **URL de Google y pide un código de un solo uso**; él abre la URL con su cuenta y pega el código. Yo nunca introduzco credenciales ni veo más que el código si él me lo pasa. Confirma con `agy usage` (debe mostrar la cuota).
     - En la nube el token vive en el contenedor solo mientras dure la sesión: en entornos efímeros hay que repetir instalación y login en cada sesión nueva. Para revocarlo: cuenta de Google → Seguridad → Acceso de terceros → Antigravity, o `/logout` dentro de `agy`.
     - Durante el login aparece una casilla para compartir interacciones y mejorar Antigravity (viene marcada): no la decido por el usuario, dile que la revise. Tampoco aceptes por él la confianza de carpetas.
     - No uses `agy --remote-agent` ni `agy remote-control`: `--remote-agent` no admite `-p` y puede no estar activado en la cuenta (`cloud conversations are not enabled`); `remote-control` exige systemd/dbus. El plugin solo necesita `agy -p`.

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
