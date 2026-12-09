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
