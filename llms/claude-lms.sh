localclaude() {
  local model=$(curl -fsSL "http://localhost:1234/api/v1/models" | jq -r 'first(.models[] | select(.loaded_instances | length > 0)).loaded_instances[0].id')

  if [[ -n "$1" && "$1" != -* ]]; then
    model="$1"
    shift
  fi

  if [ -z "$model" ]; then
    echo "No model loaded in LM Studio" >&2
    return 1
  fi

  local settings
  settings=$(jq -n --arg model "$model" '{
    model: $model,
    env: {
      ANTHROPIC_BASE_URL: "http://localhost:1234",
      ANTHROPIC_AUTH_TOKEN: "lmstudio",
      CLAUDE_CODE_ATTRIBUTION_HEADER: "0",
      ANTHROPIC_DEFAULT_OPUS_MODEL: $model,
      ANTHROPIC_DEFAULT_SONNET_MODEL: $model,
      ANTHROPIC_DEFAULT_HAIKU_MODEL: $model
    }
  }') || return

  claude --settings "$settings" "$@"
}
