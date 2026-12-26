---
name: colab
description: Run code on Google Colab (CPU, GPU or TPU runtimes) from the terminal with Google's Colab CLI, including headless cloud sessions with no browser. Use when the user says "/colab", "run this on Colab", "use a Colab GPU", "upload to Colab", "corre esto en Colab", or wants to sign in to or out of Colab.
---

# Colab

`colab.sh`, in the same folder as this file, installs Google's `google-colab-cli`, handles the sign-in and forwards every other argument to it. Below, `colab.sh` means `bash "<absolute path of this folder>/colab.sh"`.

## 1. Check
`colab.sh status` → `installed=<yes|no> credential=<yes|no> gcloud=<yes|no> tmux=<yes|no>`. If anything is `no`, run `colab.sh install`: in cloud containers without asking, on the user's own machine only after they agree. `login` also installs `gcloud` and `tmux`, so the same rule applies to it.

## 2. Sign in (only if `credential=no`)
1. Tell the user first: the sign-in grants access to their whole Google Cloud (`cloud-platform` is mandatory for `gcloud`), so an account without Cloud projects or billing is safer. Go on once they agree.
2. `colab.sh login` → give the user `LOGIN_URL`.
3. `colab.sh code <code>` with the code they paste back.

## 3. Keep the sign-in across machines (optional, only if the user asks)
1. `colab.sh export <file>`, in a temporary folder the user can open, never in a repository.
2. The user copies its content into a secret environment variable named `COLAB_ADC_B64` in their cloud environment settings. Never print it in the chat.
3. Delete the file. Warn them that anything running in that environment can read the variable, so a dedicated environment is best.

With the variable set, new sessions are signed in without any step.

## 4. Use
| Task | Command |
|---|---|
| List runtimes | `colab.sh sessions` |
| Create | `colab.sh new -s <name>` (`--gpu T4`, `--tpu v6e1`; availability depends on the account tier) |
| Run a file | `colab.sh exec -s <name> -f script.py` (also `.ipynb`) |
| One-off job | `colab.sh run --gpu T4 script.py` (releases the runtime at the end) |
| Files | `colab.sh upload -s <name> local remote`, `download`, `ls`, `rm` |
| Packages | `colab.sh install -s <name> <pkg>` |
| State of a runtime | `colab.sh status -s <name>` |
| Release | `colab.sh stop -s <name>` |

- `exec` and `run` give up after 30 seconds without output: add `--timeout 0` for long or silent jobs.
- `credential=yes` only means that there is a saved credential. `colab.sh usage` (balance of compute units) fails if Google rejects it: then sign in again (step 2). `sessions` prints "No active sessions" even then, so that alone does not prove that nothing is running.
- A runtime consumes quota or compute units until stopped: stop what you created once its outputs are downloaded.
- Runtimes are temporary: keep results in Drive or a repository.
- `repl`, `auth`, `drivemount` and `ssh` without a command need a person at a terminal.
- Run `colab.sh <command> --help` for the rest.

## Sign out
`colab.sh logout` revokes the token at Google. Ask first: it also invalidates the copy saved in `COLAB_ADC_B64`, and Google may end other `gcloud` sign-ins of the same account.
