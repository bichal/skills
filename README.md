# skills

Marketplace personal de plugins para Claude Code.

## Usar en cualquier equipo (una vez)
```
/plugin marketplace add bichal/skills
/plugin install gemini-kit@bichal-skills
```
Si el repo es privado, el equipo necesita acceso a GitHub. Para actualizar: `/plugin marketplace update bichal-skills`.

| Plugin | Qué hace |
|---|---|
| [`gemini-kit/`](gemini-kit/) | `/gemini <tarea>` delega la tarea a Gemini (Antigravity CLI); `/council` hace que Gemini revise el código de Claude, con hook `Stop` automático. |

## Sesiones en la nube
En un entorno de Claude Code alojado por Anthropic, la sesión **no** carga los marketplaces declarados en el `.claude/settings.json` de un repo ni los plugins instalados en tu equipo ([qué se hereda](https://code.claude.com/docs/en/cloud-environments.md#what-carries-over-from-your-setup)). Los plugins para la nube se añaden a la **cuenta de claude.ai**:
1. Abre [claude.ai/customize/plugins](https://claude.ai/customize/plugins) y añade el marketplace `bichal/skills` (repo público de GitHub).
2. Activa `gemini-kit`.
3. Abre una **sesión nueva** en la nube.
Después, `agy` se instala y se loguea por URL + código (ver `gemini-kit/README.md`). Verificado solo en la documentación, no en una sesión real.
