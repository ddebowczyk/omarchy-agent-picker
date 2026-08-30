#!/usr/bin/env bash

set -euo pipefail

project_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
plugin_id="ddebowczyk.agent-picker"
plugin_dir="$HOME/.config/omarchy/plugins/$plugin_id"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
config_dir="$config_home/omarchy-agent-picker"
config_file="$config_dir/agents.json"
settings_file="$config_dir/config.json"
configure_binding="$HOME/.local/bin/omarchy-agent-picker-configure"
reset_config=false
reset_settings=false
no_enable=false

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--reset-config] [--reset-settings] [--no-enable]

Install or update the local Omarchy agent-picker plugin.

Options:
  --reset-config  Replace the user agent data file with the bundled template.
  --reset-settings  Replace the shortcut settings with the bundled template.
  --no-enable     Install and validate without enabling the shell plugin.
USAGE
}

while (($#)); do
  case "$1" in
    --reset-config) reset_config=true ;;
    --reset-settings) reset_settings=true ;;
    --no-enable) no_enable=true ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

install -d "$plugin_dir" "$plugin_dir/bin" "$plugin_dir/data" "$config_dir" "$HOME/.local/bin"
install -m 0644 "$project_root/manifest.json" "$plugin_dir/manifest.json"
install -m 0644 "$project_root/AgentPicker.qml" "$plugin_dir/AgentPicker.qml"
install -m 0644 "$project_root/data/agents.json" "$plugin_dir/data/agents.json"
install -m 0644 "$project_root/data/config.json" "$plugin_dir/data/config.json"
install -m 0755 "$project_root/bin/launch-agent" "$plugin_dir/bin/launch-agent"
install -m 0755 "$project_root/bin/omarchy-agent-picker" "$HOME/.local/bin/omarchy-agent-picker"
install -m 0755 "$project_root/bin/configure-binding" "$HOME/.local/bin/omarchy-agent-picker-configure"

if [[ $reset_config == true || ! -f "$config_file" ]]; then
  install -m 0644 "$project_root/data/agents.json" "$config_file"
fi

if [[ $reset_settings == true || ! -f "$settings_file" ]]; then
  install -m 0644 "$project_root/data/config.json" "$settings_file"
fi

jq empty "$settings_file"
"$configure_binding"

omarchy plugin validate "$plugin_dir"

if [[ $no_enable == false ]]; then
  omarchy plugin enable "$plugin_id"
fi

omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

echo "Installed $plugin_id in $plugin_dir"
echo "Agent data: $config_file"
echo "Picker settings: $settings_file"
