#!/usr/bin/env bash
# colab.sh: run Google's Colab CLI on any machine, including headless cloud containers.
# Usage:
#   colab.sh status          -> installed=<yes|no> credential=<yes|no> gcloud=<yes|no>
#   colab.sh install         -> installs google-colab-cli (uv, else pip)
#   colab.sh login           -> starts the Google sign-in in a detached tmux session, prints LOGIN_URL=<url>
#   colab.sh code <code>     -> sends the one-time code from the Google page
#   colab.sh export <file>   -> writes the credential as base64, to be saved as the COLAB_ADC_B64 secret
#   colab.sh logout          -> revokes the token at Google and deletes the local credential
#   colab.sh <args...>       -> runs `colab --auth=adc <args...>`
# The credential lives in its own directory (COLAB_CONFIG_DIR), apart from the regular gcloud one.
set -uo pipefail
export PATH="$HOME/.local/bin:$PATH"
DIR=${COLAB_CONFIG_DIR:-$HOME/.config/colab-adc}
CRED="$DIR/application_default_credentials.json"
SESSION=colab-login
SCOPES=openid,https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/userinfo.email,https://www.googleapis.com/auth/colaboratory

installed() { command -v colab >/dev/null 2>&1; }
die() { echo "$1" >&2; exit "${2:-1}"; }

# Recreate the credential from the secret on a fresh machine. A local sign-in takes precedence.
restore() {
  [ -s "$CRED" ] && return 0
  [ -n "${COLAB_ADC_B64:-}" ] || return 1
  (umask 077; mkdir -p "$DIR" && printf %s "$COLAB_ADC_B64" | base64 -d > "$CRED") \
    || { rm -f "$CRED"; echo "COLAB_ADC_B64 is not valid base64" >&2; return 1; }
}

install_cli() {
  installed && return 0
  if command -v uv >/dev/null 2>&1; then uv tool install -q google-colab-cli >&2
  else python3 -m pip install -q --user google-colab-cli >&2; fi
  installed || die "could not install google-colab-cli"
}

case "${1:-status}" in
  status)
    restore
    echo "installed=$(installed && echo yes || echo no) credential=$([ -s "$CRED" ] && echo yes || echo no) gcloud=$(command -v gcloud >/dev/null && echo yes || echo no)" ;;

  install)
    install_cli; colab version ;;

  login)
    command -v gcloud >/dev/null || die "gcloud is required: https://cloud.google.com/sdk/docs/install" 3
    command -v tmux >/dev/null || die "NO_TMUX: run in a terminal: CLOUDSDK_CONFIG=$DIR gcloud auth application-default login --scopes=$SCOPES" 4
    tmux kill-session -t "$SESSION" 2>/dev/null
    (umask 077; mkdir -p "$DIR")
    # Very wide window so the URL is printed on one line.
    tmux new-session -d -s "$SESSION" -x 2000 -y 50 \
      "CLOUDSDK_CONFIG='$DIR' gcloud auth application-default login --no-launch-browser --scopes=$SCOPES; sleep 60"
    url=
    for _ in $(seq 1 60); do
      url=$(tmux capture-pane -p -J -t "$SESSION" 2>/dev/null | grep -o 'https://accounts\.google\.com/[^ ]*' | head -1)
      [ -n "$url" ] && break
      sleep 0.5
    done
    [ -n "$url" ] || die "no sign-in URL"
    echo "LOGIN_URL=$url" ;;

  code)
    [ -n "${2:-}" ] || die "usage: colab.sh code <code>" 2
    tmux has-session -t "$SESSION" 2>/dev/null || die "no sign-in in progress: run 'colab.sh login' first"
    before=$(cksum "$CRED" 2>/dev/null)
    tmux send-keys -t "$SESSION" -l -- "$2" && tmux send-keys -t "$SESSION" Enter
    for _ in $(seq 1 30); do
      [ -s "$CRED" ] && [ "$(cksum "$CRED")" != "$before" ] && break
      sleep 1
    done
    tmux kill-session -t "$SESSION" 2>/dev/null
    [ -s "$CRED" ] && [ "$(cksum "$CRED")" != "$before" ] || die "signed_in=no (wrong or expired code: run 'colab.sh login' again)"
    chmod 600 "$CRED"; echo "signed_in=yes" ;;

  export)
    [ -n "${2:-}" ] || die "usage: colab.sh export <file>" 2
    restore || die "not signed in"
    out_dir=$(dirname "$2")
    git -C "$out_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 && die "refusing to write a credential inside a git repository"
    (umask 077; base64 < "$CRED" | tr -d '\n' > "$2") && echo "written: $2" ;;

  logout)
    tmux kill-session -t "$SESSION" 2>/dev/null
    restore || { echo "signed_in=no revoked=none"; exit 0; }
    # The token goes through stdin, never on the command line.
    code=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["refresh_token"], end="")' "$CRED" \
      | curl -sS --max-time 20 -o /dev/null -w '%{http_code}' --data-urlencode token@- https://oauth2.googleapis.com/revoke)
    # 400 means Google no longer accepts the token.
    case "$code" in 200) revoked=yes ;; 400) revoked=already ;; *) die "revoke failed (HTTP $code): credential kept so you can retry" ;; esac
    rm -f "$CRED"
    echo "signed_in=no revoked=$revoked" ;;

  *)
    restore || die "not signed in: run 'colab.sh login'" 3
    install_cli
    GOOGLE_APPLICATION_CREDENTIALS="$CRED" exec colab --auth=adc "$@" ;;
esac
