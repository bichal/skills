---
name: gemini
description: Delega una tarea a Gemini (Antigravity CLI) en vez de hacerla Claude, para aprovechar su cuota gratuita. Úsalo cuando el usuario escriba "/gemini <tarea>", "usa gemini para…", "que lo haga gemini" o similar (arreglar, explicar, investigar, escribir código).
---

# Gemini: delegar la tarea a Gemini

El texto tras `/gemini` es la tarea. Claude no la ejecuta: la pasa a Gemini, comprueba el resultado y lo resume.

## Pasos
1. **Dependencias:** `bash "${CLAUDE_PLUGIN_ROOT}/bin/gemini-run" --check`. Si `missing=agy`, sigue el Paso 0 de la skill `council` (preguntar con AskUserQuestion; no instalar sin un sí explícito; el login por URL + código lo hace el usuario, también en la nube, y allí puede repetirse en cada sesión nueva). Si `agy` está pero `agy usage` falla, falta el login: pídeselo igual.
2. **Elige modo y esfuerzo:**
   - Modo `plan` (solo lectura): explicar, investigar, revisar, proponer. Es el valor por defecto.
   - Modo `edit`: solo si la tarea pide modificar archivos ("arregla", "implementa", "refactoriza"). Gemini podrá editar archivos pero **no ejecutar comandos**.
   - Esfuerzo `low` para tareas triviales, `medium` (def.) para lo normal, `high` solo para algo complejo o delicado. Nunca xhigh/max.
3. **Ejecuta** desde la raíz del proyecto, con una tarea autosuficiente (rutas, qué ha de cumplirse, "no ejecutes comandos"):
   `bash "${CLAUDE_PLUGIN_ROOT}/bin/gemini-run" -m <plan|edit> -e <low|medium|high> "<tarea>"`
   Lee `response` del JSON. Una cuota baja baja el modelo sola o omite la llamada (sale con código 0 y un aviso en stderr: en ese caso, haz tú la tarea o dilo al usuario).
4. **Verifica antes de dar por bueno:** tras un `edit`, mira `git diff` y comprueba que cumple lo pedido y no toca nada ajeno. Gemini puede equivocarse; corrige o descarta lo malo e informa de ello.
5. **Informa** en pocas líneas: qué hizo Gemini, qué cambió y qué verificaste.

## Notas
- Gemini no puede ejecutar comandos (los permisos se deniegan en modo no interactivo): lo que requiera correr tests o instalar algo lo haces tú.
- Envía el contenido relevante a Google: no lo uses con datos sensibles o del centro sin permiso del usuario.
- Ajustes: `COUNCIL_TIMEOUT` (def. 600 s), `COUNCIL_MODEL`, `COUNCIL_FAMILY`, `COUNCIL_MIN_QUOTA`, `COUNCIL_DRYRUN=1`.
- En la nube funciona igual una vez instalado `agy` y hecho el login; no uses `--remote-agent`.
- Solo bash (Linux, macOS, Git Bash, WSL); no hay versión PowerShell de esta skill.
