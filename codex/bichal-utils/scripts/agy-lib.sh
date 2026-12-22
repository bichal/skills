# agy-lib.sh — efficient Gemini model selection (sourced). Never xhigh/max, Gemini quota pool only.
# pick_model EFF FAM  → define MODEL, Q5, QW. Returns 0 ok, 10 quota exhausted (skip), 11 no suitable model.
pick_model() {
  local EFF="$1" FAM="$2" STATE="$HOME/.cache/agy" USAGE MF OK FAMS c e f
  mkdir -p "$STATE"
  [ -n "${AGY_FAMILY:-}" ] && FAM="$AGY_FAMILY"
  local UF="$STATE/usage.txt"
  if [ ! -s "$UF" ] || [ -n "$(find "$UF" -mmin +2 2>/dev/null)" ]; then agy usage 2>/dev/null </dev/null > "$UF.tmp.$$" && [ -s "$UF.tmp.$$" ] && mv "$UF.tmp.$$" "$UF"; rm -f "$UF.tmp.$$"; fi
  USAGE=$(cat "$UF" 2>/dev/null)
  _q(){ awk -F'\t' -v k="$1" '$1=="Gemini Models" && index($2,k){gsub(/%/,"",$3);print $3+0;exit}' <<<"$USAGE"; }
  Q5=$(_q "Five Hour"); QW=$(_q "Weekly"); Q5=${Q5:-100}; QW=${QW:-100}
  if [ "$Q5" -lt "${AGY_MIN_QUOTA:-10}" ] || [ "$QW" -lt 5 ]; then
    echo "Skipped: Gemini quota low (5h=${Q5}%, weekly=${QW}%)" >&2; return 10; fi
  if [ "$Q5" -lt 30 ] || [ "$QW" -lt 15 ]; then EFF=low; FAM=helium; fi
  # The heavy family (default carbon, AGY_HEAVY_FAMILY) drains quota fast: only with plenty left, else step down to neon.
  if [ "$FAM" = "${AGY_HEAVY_FAMILY:-carbon}" ] && { [ "$Q5" -lt 50 ] || [ "$QW" -lt 30 ]; }; then FAM=neon; fi
  MF="$STATE/models.txt"
  if [ ! -s "$MF" ] || [ -n "$(find "$MF" -mmin +360 2>/dev/null)" ]; then
    agy models 2>/dev/null </dev/null | cut -f1 | grep -E '^gemini-' > "$MF.tmp.$$" && [ -s "$MF.tmp.$$" ] && mv "$MF.tmp.$$" "$MF"; rm -f "$MF.tmp.$$"; fi
  # The version is optional: gemini-4-neon-low, gemini-helium-low.
  OK=$(grep -E '^gemini-([0-9]+(\.[0-9]+)?-)?[a-z][a-z0-9]*-(low|medium|high)$' "$MF" 2>/dev/null)
  MODEL="${AGY_MODEL:-}"
  if [ -z "$MODEL" ]; then
    # Not every account has every family: fall back to neon (from the heavy one), helium and then hydrogen, the cheap family before it.
    FAMS="helium hydrogen"; [ "$FAM" = "${AGY_HEAVY_FAMILY:-carbon}" ] && FAMS="neon $FAMS"
    for f in "$FAM" $FAMS; do for e in $EFF medium low; do
      c=$(grep -E -- "-${f}-${e}$" <<<"$OK" | sort -V | tail -1); [ -n "$c" ] && { MODEL=$c; break 2; }
    done; done
    [ -z "$MODEL" ] && MODEL=$(grep -E -- "-${EFF}$" <<<"$OK" | grep -v -- "-${AGY_HEAVY_FAMILY:-carbon}-" | sort -V | tail -1)
  fi
  case "$MODEL" in ""|*xhigh|*max|claude-*|gpt-*) echo "No suitable Gemini model" >&2; return 11;; esac
  return 0
}

# agy_diff [git diff args]: tracked changes (HEAD, or the empty tree in a repo without commits) plus
# NEW untracked text files (respecting .gitignore, skipping binaries and files > 200 KB).
agy_diff() {
  if [ $# -gt 0 ]; then git diff "$@"; return; fi
  local base=HEAD f
  git rev-parse --verify -q HEAD >/dev/null || base=$(git hash-object -t tree /dev/null)
  git diff "$base"
  git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    [ -f "$f" ] && [ "$(wc -c <"$f")" -le 200000 ] && grep -Iq . "$f" 2>/dev/null && git diff --no-index -- /dev/null "$f"
  done
  return 0
}
