# Configuring picker agents

The picker reads its live agent list from:

```text
${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/agents.json
```

The checked-in template is [`../data/agents.json`](../data/agents.json). The
live file is the one the running picker uses. `./install.sh` does not overwrite
an existing live file unless `--reset-config` is supplied.

## Configure the activation shortcut

The live shortcut setting is:

```text
${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/config.json
```

Edit the `shortcut` value, then apply it:

```json
{
  "version": 1,
  "shortcut": "SUPER + ALT + P"
}
```

```bash
omarchy-agent-picker-configure
```

The utility updates only the marked agent-picker block in the user
`~/.config/hypr/bindings.lua`, preserves unrelated bindings, migrates the
original unmarked picker binding, and reloads Hyprland. The bundled default is
`SUPER + SHIFT + CTRL + A`. The value may be any valid Hyprland shortcut string,
such as `SUPER + ALT + P` or `PRINT`.

To restore the bundled shortcut setting:

```bash
./install.sh --reset-settings
```

## Add an agent

1. Confirm the CLI is installed and on the launcher's `PATH`:

   ```bash
   command -v my-agent
   my-agent --version
   ```

2. Add an object to the `agents` array in the live `agents.json`:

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

   `args` is optional; when present it must be an array of fixed argument
   strings. Arguments are passed directly to the executable, without shell
   interpolation.

3. Validate the JSON and refresh the shell plugin if the picker does not
   update automatically:

   ```bash
   jq empty "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/agents.json"
   omarchy-shell shell rescanPlugins
   ```

When maintaining this project, add the same entry to `data/agents.json` so a
fresh install includes it. Do not run `./install.sh --reset-config` merely to
copy a template over a customized live file.

## Hide an unused agent

Set its `enabled` value to `false`:

```json
"enabled": false
```

This keeps the entry available for later re-enabling while removing it from
the picker. No CLI uninstall is performed.

## Permanently remove an agent

Delete the complete object for that agent from the `agents` array in the live
file. Also delete it from `data/agents.json` if it should no longer be part of
the project template. Keep the JSON commas valid, then run:

```bash
jq empty "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy-agent-picker/agents.json"
omarchy-shell shell rescanPlugins
```

Removing a row only removes it from this picker; it does not uninstall the
agent CLI or delete its credentials, sessions, or configuration. Handle those
separately and only when explicitly wanted.

## Enable the bundled Hermes or Amp entries

After installing the relevant CLI, change its entry to `"enabled": true`:

```bash
command -v hermes
command -v amp
```

The bundled commands are `hermes` for Hermes Agent and `amp` for Amp Code.
