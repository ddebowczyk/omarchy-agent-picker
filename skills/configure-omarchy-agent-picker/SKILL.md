---
name: configure-omarchy-agent-picker
description: Add, enable, disable, or remove terminal agents from the user-configurable Omarchy Agent Picker.
metadata:
  short-description: Manage picker agent entries
---

# Configure the Omarchy Agent Picker

Use this skill when changing which terminal coding agents appear in the local
Omarchy Agent Picker. The picker is data-driven; agent rows belong in the JSON
configuration, not in QML or shell code.

## Files and source of truth

- Edit the live file at `${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/agents.json`.
- When maintaining the plugin project, keep its bundled template
  `data/agents.json` in sync.
- The installed plugin copy is under
  `${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/ddebowczyk.agent-picker/`;
  do not edit it directly.
- `./install.sh` preserves an existing live config. `--reset-config` replaces
  it, so use that option only when the user explicitly wants to discard their
  customized list.

## Agent entry format

Add an object inside the top-level `agents` array:

```json
{
  "id": "my-agent",
  "label": "My Agent",
  "command": "my-agent",
  "args": [],
  "enabled": true,
  "description": "My terminal coding agent"
}
```

Use a unique stable `id`, a human-readable `label`, and the executable name in
`command`. `args` must be an array of fixed strings; the launcher passes them
as argv elements and does not interpret shell syntax. Check an enabled command
with `command -v <command>` before claiming it is ready. Installing a missing
CLI or configuring credentials requires separate user authorization; adding a
row alone does not authorize either action.

## Enable, hide, and remove

- To show an existing row, set `"enabled": true`.
- To hide an unused row without losing its recipe, set `"enabled": false`.
- To permanently remove it from the picker, delete its complete object from
  the live `agents` array. If the project template should also forget it,
  delete it from `data/agents.json`.

Disabling or deleting a row must not uninstall the CLI or remove its
credentials, sessions, or other agent data. Those are separate operations and
must be requested explicitly.

## Validate and apply

After editing, validate the live and template JSON with `jq empty`. Preserve
other user entries and valid commas. The running plugin watches the live file;
if it does not reload immediately, run:

```bash
omarchy-shell shell rescanPlugins
```

If the project source or plugin implementation changed, run `./install.sh`
from the project directory to refresh the installed copy, then validate with:

```bash
omarchy plugin validate ~/.config/omarchy/plugins/ddebowczyk.agent-picker
```

Do not change the Hyprland binding or QML just to add or remove an agent.

## Change the activation shortcut

The live shortcut is stored separately at
`${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/config.json`:

```json
{
  "version": 1,
  "shortcut": "SUPER + SHIFT + CTRL + A"
}
```

Edit `shortcut`, then run `omarchy-agent-picker-configure` or the project
installer. The utility maintains only the marked agent-picker block in the
user Hyprland bindings file, preserves unrelated bindings, migrates the old
unmarked block, and reloads Hyprland. Do not hand-edit the managed block for
routine shortcut changes. Use `./install.sh --reset-settings` to restore the
bundled shortcut value; this does not reset the agent list.
