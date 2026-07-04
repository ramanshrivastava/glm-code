# glm-code — launch Claude Code routed to Z.ai's GLM models.
#
# This file defines a single `glm` shell function. install.sh copies it to
# ~/.config/glm-code/glm.sh and sources it from your shell rc. `glm` behaves
# exactly like `claude`, except it talks to Z.ai's GLM models and keeps its own
# config dir — your plain `claude` command is untouched, so you can run both at
# once in separate terminals.
#
# Override any of these before calling if you want different behavior:
#   ZAI_KEY_FILE      path to the key file            (default ~/.zai_key)
#   GLM_CONFIG_DIR    isolated Claude config dir       (default ~/.claude-glm)
#   GLM_OPUS_MODEL    model for the "opus" tier        (default glm-5.2)
#   GLM_SONNET_MODEL  model for the "sonnet" tier      (default glm-5.2)
#   GLM_HAIKU_MODEL   model for the "haiku" tier        (default glm-4.7)

glm() {
  local keyfile="${ZAI_KEY_FILE:-$HOME/.zai_key}" key
  [ -f "$keyfile" ] || { echo "glm: missing $keyfile — run install.sh or paste your Z.ai key there" >&2; return 1; }
  key="$(tr -d '[:space:]' < "$keyfile")"
  if [ -z "$key" ] || [ "$key" = "PASTE_YOUR_ZAI_KEY_HERE" ]; then
    echo "glm: no key set yet — paste your Z.ai API key into $keyfile" >&2
    return 1
  fi
  CLAUDE_CONFIG_DIR="${GLM_CONFIG_DIR:-$HOME/.claude-glm}" \
  ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic" \
  ANTHROPIC_AUTH_TOKEN="$key" \
  ANTHROPIC_DEFAULT_OPUS_MODEL="${GLM_OPUS_MODEL:-glm-5.2}" \
  ANTHROPIC_DEFAULT_SONNET_MODEL="${GLM_SONNET_MODEL:-glm-5.2}" \
  ANTHROPIC_DEFAULT_HAIKU_MODEL="${GLM_HAIKU_MODEL:-glm-4.7}" \
  command claude "$@"
}
