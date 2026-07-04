#!/usr/bin/env bash
# glm-code uninstaller — removes the shell hook and installed function.
# Leaves your key file (~/.zai_key) alone; delete it yourself if you want.
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/glm-code"
KEYFILE="${ZAI_KEY_FILE:-$HOME/.zai_key}"
BEGIN="# >>> glm-code >>>"
END="# <<< glm-code <<<"

unwire_rc() {
  local rc="$1"
  [ -f "$rc" ] || return 0
  if grep -qF "$BEGIN" "$rc" 2>/dev/null; then
    local tmp; tmp="$(mktemp)"
    sed "/^$BEGIN$/,/^$END$/d" "$rc" > "$tmp"
    printf '%s\n' "$(cat "$tmp")" > "$rc"
    rm -f "$tmp"
    echo "  • removed hook from $rc"
  fi
}

echo "glm-code: uninstalling…"
unwire_rc "$HOME/.zshrc"
unwire_rc "$HOME/.bashrc"

if [ -d "$CONFIG_DIR" ]; then
  rm -rf "$CONFIG_DIR"
  echo "  • removed $CONFIG_DIR"
fi

echo
echo "Done. Your key file $KEYFILE was left in place."
echo "Remove it too if you like:  rm $KEYFILE"
