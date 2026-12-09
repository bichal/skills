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
En la nube no se usa `/plugin`: el plugin se activa desde `.claude/settings.json` del repo con el que abres la sesión (este repo ya lo trae). Para otro repo, copia ese fichero. Hay que abrir una **sesión nueva** tras añadirlo. Después, `agy` se instala y se loguea por URL + código (ver `gemini-kit/README.md`).
