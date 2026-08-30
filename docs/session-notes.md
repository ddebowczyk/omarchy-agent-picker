# Session notes

Date: 2026-08-30

## Backgrounds

The active theme was `Hermarchy`. Two downloaded archives in `~/Downloads`
were inspected:

- `black-shiny-wallpaper-background-design.zip`
- `dark-black-background-design-with-stripes.zip`

Their JPG assets were placed in the Hermarchy theme as:

- `01-black-shiny.jpg`
- `02-dark-black-stripes.jpg`

The original three Hermarchy PNG wallpapers were moved to:

```text
~/.config/omarchy/backups/hermarchy-backgrounds-20260830-091644/
```

Hermarchy was reapplied and Omarchy reported `Black Shiny` as the active
background.

## Agents

Claude Code was installed by triggering Omarchy's lazy launcher:

```bash
claude --version
```

Installed version at the time was `2.1.251`. The persistent default remained
`codex`.

## Picker evolution

The first implementation used a shell script with a hard-coded case statement.
It was then replaced by this Omarchy shell overlay plugin. The current
shortcut is a user Hyprland override, while the selectable agent rows are
loaded from `~/.config/omarchy-agent-picker/agents.json`.
