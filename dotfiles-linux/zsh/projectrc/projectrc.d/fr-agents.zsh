# Load the service's Slack bot token for FR Agents commands in this shell.
() {
  local slack_env="${XDG_CONFIG_HOME:-$HOME/.config}/fr-agents/slack.env"
  local line
  [[ -f $slack_env && -r $slack_env ]] || return 0

  while IFS= read -r line; do
    if [[ $line == FR_AGENTS_SLACK_BOT_TOKEN=* ]]; then
      export "$line"
      return 0
    fi
  done < "$slack_env"
}
