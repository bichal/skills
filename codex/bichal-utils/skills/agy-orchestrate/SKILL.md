---
name: agy-orchestrate
description: Split a big task across agy (Antigravity CLI, Gemini) model tiers - hydrogen (cheap, fast), neon (mid) and carbon (heaviest, very high quota use, last resort) - and combine the results. "gemini" is an alias for agy. Use when the user says "orchestrate", "split this between hydrogen/neon/carbon", "use all the agy models", "fan out with gemini", "orquesta con hydrogen, neon y carbon", or a task has many independent parts of different difficulty.
---

## Codex execution

Resolve `BICHAL_PLUGIN_ROOT` to the absolute plugin directory containing this skill, two levels above its `SKILL.md` file (the parent of `skills/`). Substitute that absolute path in commands below on every invocation. Use Bash on Linux/macOS, WSL or Git Bash on Windows. The variable is a path convention and is not automatically exported by Codex. Ask before installing software or changing authentication. Send code or images to Google only with the user's authorization.

# agy-orchestrate: hydrogen → neon → carbon

You plan, dispatch, verify and merge. agy models do the bulk work. Each call is `agy-run` (read-only by default, no shell commands for Gemini).

## Tiers (cost ascending; carbon drains quota fast)
| Tier | Use for | Flags |
|---|---|---|
| **hydrogen** | bulk and mechanical: summaries and notes on files you name, classification, per-file notes, image checks, first drafts, boilerplate | `-f hydrogen -e low` |
| **neon** | real work: write/modify a module, review, reason across files, plan | `-f neon -e medium` |
| **carbon** | only what the cheaper tiers got wrong or can't do: hard design, subtle bugs, security-sensitive review. **One call at a time, never in parallel, never as a first attempt** | `-f carbon -e medium` |

Never xhigh/max. If the family names don't match what `agy models` lists, the script falls back to the nearest model it finds; `AGY_FAMILY` forces one family (low-quota downgrades still apply).

## Steps
1. **Dependencies:** `agy-run --check`; if not ready, follow Step 0 of the `agy-council` skill. Then check quota: `agy usage`. Below ~30% (5h) or ~15% (weekly) stay on hydrogen only; carbon is auto-downgraded to neon under 50%/30% anyway.
2. **Decompose** into independent units with a self-contained prompt each (paths, acceptance criteria, "do not run commands"). Tell the user the plan in 3-6 lines: unit → tier.
3. **Fan out hydrogen** (max 3 at once, as background Bash jobs, each writing to its own file; first `SCRATCH=$(mktemp -d)`):
   `bash "${BICHAL_PLUGIN_ROOT}/scripts/agy-run" -m plan -f hydrogen -e low "<unit>" > $SCRATCH/h1.json &` … then `wait`.
4. **Escalate by evidence, not by feeling:** a unit whose result is empty, contradictory or fails your check goes to neon with the failure described; neon failures go to carbon, once. Edits (`-m edit`) run sequentially, never two on the same files.
5. **Verify everything:** read each `response` skeptically, check claims against the code, run tests/linters yourself (Gemini can't run commands), inspect `git diff` after any edit. Discard bad output and say so.
6. **Merge and report:** one answer: what each tier did, what was rejected, what you verified, calls spent per tier (hydrogen n, neon n, carbon n).

## Rules
- Gemini in plan mode can only read files you name (no search/listing): put the exact paths in each unit's prompt.
- Hard cap of **12 agy calls per orchestration** and **1 carbon call** unless the user raises it.
- Don't orchestrate what is cheaper to do directly: one file, one question, a quick fix.
- Content is sent to Google: no sensitive or school data without the user's OK.
- Low quota or a skipped call (exit 0 + stderr notice): do that unit yourself or tell the user.
