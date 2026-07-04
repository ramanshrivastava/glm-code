#!/usr/bin/env bash
# glm-code installer — idempotent. Safe to re-run.
#
#   ./install.sh                 interactive (prompts for your Z.ai key)
#   ./install.sh --key <KEY>     non-interactive
#   ZAI_KEY=<KEY> ./install.sh   non-interactive via env
#
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/glm-code"
KEYFILE="${ZAI_KEY_FILE:-$HOME/.zai_key}"
PLACEHOLDER="PASTE_YOUR_ZAI_KEY_HERE"
BEGIN="# >>> glm-code >>>"
END="# <<< glm-code <<<"

# --- parse args --------------------------------------------------------------
KEY="${ZAI_KEY:-}"
while [ $# -gt 0 ]; do
  case "$1" in
    --key) KEY="${2:-}"; shift 2 ;;
    --key=*) KEY="${1#--key=}"; shift ;;
    -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "install.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done

echo "glm-code: installing…"

# --- 1. copy the function to a stable, clone-independent location -------------
mkdir -p "$CONFIG_DIR"
cp "$SRC_DIR/glm.sh" "$CONFIG_DIR/glm.sh"
echo "  • installed function → $CONFIG_DIR/glm.sh"

# --- 2. wire it into the shell rc files (strip old block, then append) --------
wire_rc() {
  local rc="$1"
  [ -e "$rc" ] || : > "$rc"   # create if missing
  # remove any previous glm-code block so re-running never duplicates
  if grep -qF "$BEGIN" "$rc" 2>/dev/null; then
    local tmp; tmp="$(mktemp)"
    sed "/^$BEGIN$/,/^$END$/d" "$rc" > "$tmp"
    # drop a trailing blank line left behind, then move back
    printf '%s\n' "$(cat "$tmp")" > "$rc"
    rm -f "$tmp"
  fi
  {
    printf '\n%s\n' "$BEGIN"
    printf '[ -f "%s/glm.sh" ] && . "%s/glm.sh"\n' \
      "\$HOME/.config/glm-code" "\$HOME/.config/glm-code"
    printf '%s\n' "$END"
  } >> "$rc"
  echo "  • wired into $rc"
}

# Install into whichever rc files make sense for zsh + bash: an rc gets wired if
# it already exists, or if it's the file for the user's current login shell.
CUR_SHELL="$(basename "${SHELL:-}")"
if [ -e "$HOME/.zshrc" ] || [ "$CUR_SHELL" = "zsh" ]; then
  wire_rc "$HOME/.zshrc"
fi
if [ -e "$HOME/.bashrc" ] || [ "$CUR_SHELL" = "bash" ]; then
  wire_rc "$HOME/.bashrc"
fi

# --- 3. set up the key -------------------------------------------------------
key_is_set() {
  [ -f "$KEYFILE" ] || return 1
  local k; k="$(tr -d '[:space:]' < "$KEYFILE")"
  [ -n "$k" ] && [ "$k" != "$PLACEHOLDER" ]
}

if key_is_set; then
  echo "  • key already present at $KEYFILE — leaving it untouched"
else
  if [ -z "$KEY" ] && [ -t 0 ]; then
    printf "  Paste your Z.ai API key (input hidden, blank to set later): "
    read -rs KEY || true
    printf "\n"
  fi
  if [ -n "$KEY" ]; then
    printf '%s\n' "$KEY" > "$KEYFILE"
    chmod 600 "$KEYFILE"
    echo "  • saved key → $KEYFILE (chmod 600)"
  else
    printf '%s\n' "$PLACEHOLDER" > "$KEYFILE"
    chmod 600 "$KEYFILE"
    echo "  • no key given — wrote placeholder to $KEYFILE (chmod 600)."
    echo "    Edit it later:  echo 'YOUR_KEY' > $KEYFILE"
  fi
fi

# --- done --------------------------------------------------------------------
cat <<EOF

Done. Reload your shell, then run glm:

    exec "\$SHELL"      # or just open a new terminal
    glm

Your normal 'claude' command is unchanged and still uses Anthropic.
EOF
