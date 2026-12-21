# AGENTS.md

## Purpose

`quickshell-oomaya` is the managed Qt6/QML desktop shell companion for `dwm-oomaya`
(panel, launcher, control center, settings hub, notifications, power menu, and system health).

## Shared Configuration Contract with `dwm-oomaya`

`dwm-oomaya` owns the Single Source of Truth (SSOT) schema and config projector:

- **Canonical Schema**: `dwm-oomaya/schema/oomaya.schema.json` (JSON Schema Draft 2020-12)
- **User SSOT File**: `${XDG_CONFIG_HOME:-$HOME/.config}/dwm-oomaya/oomaya.toml`
- **Drop-In Extensions**:
  - Custom themes: `${XDG_CONFIG_HOME:-$HOME/.config}/dwm-oomaya/themes/<name>.toml`
  - Declarative plugins: `${XDG_CONFIG_HOME:-$HOME/.config}/dwm-oomaya/plugins/<name>/plugin.toml`
- **Canonical Runtime Snapshot**: `${XDG_STATE_HOME:-$HOME/.local/state}/dwm-oomaya/resolved-config.json` (written atomically by `oomaya-config apply`)
- **Projected Legacy Files**: `hotkeys.toml`, `themes.toml`, `window-rules.toml`, `shell-mode`, `panel-widgets.conf`, `accessibility.conf`, `notification-settings.json`

### Rules for Agents Working on `quickshell-oomaya`

1. **Read-Only Consumption Preferred**: Prefer consuming `resolved-config.json` or the versioned helper protocols (`dwm-settings-*`, `dwm-panel-settings`, `dwm-accessibility-settings`, `oomaya-ctl`) instead of adding new ad-hoc `awk`/regex TOML parsers.
2. **Mutations Go Through SSOT**: When adding new user-configurable settings, update `dwm-oomaya/schema/oomaya.schema.json` and `oomaya-config` first so CLI, GUI, and agents stay in lockstep.
3. **Quickshell Plugins**: Author Quickshell extensions declaratively using a drop-in manifest (`plugins/<name>/plugin.toml` with `kind = "quickshell"` and a relative `entrypoint` QML file with no `..` traversal), then verify with `oomaya-config validate --strict`.
4. **Never Touch C Event Loop**: All desktop UI, dialogs, and rich widgets belong here in QML/helper scripts, never inside `dwm.c`.

## Required Validation

Before committing changes in `quickshell-oomaya`:

```sh
bin/quickshell-qmllint
make check
```

- Keep all shell helpers in `bin/` and `tests/` clean under `shellcheck` and `shfmt`.
- Validate visual/runtime behavior in a real or nested X11 session before claiming runtime parity.
- Never commit `.agents/`, local state, personal emails, or credentials.
