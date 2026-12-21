#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cc=$repo_root/bin/dwm-quickshell-controlcenter

work=$(mktemp -d "${TMPDIR:-/tmp}/test-qs-resolved.XXXXXX")
cleanup() {
	rm -rf -- "$work"
}
trap cleanup EXIT

fail() {
	printf 'FAIL: %s\n' "$*" >&2
	exit 1
}

mkdir -p "$work/state/dwm-oomaya" "$work/empty-config/dwm-oomaya"
cat >"$work/state/dwm-oomaya/resolved-config.json" <<'EOF'
{
  "schema_version": 1,
  "appearance": {
    "theme": "solar-custom",
    "borderpx": 2
  },
  "themes": {
    "tokyonight": { "normfgcolor": "#C0CAF5" },
    "solar-custom": { "normfgcolor": "#EEE8D5" }
  },
  "keys": [
    { "mod": "SUPER SHIFT", "key": "Return", "desc": "Primary Terminal", "func": "spawn", "cmd": "ghostty" },
    { "mod": "SUPER", "key": "q", "desc": "Close Window", "func": "killclient" }
  ]
}
EOF

# 1. themes reads directly from resolved-config.json even with no themes.toml
themes_out=$(XDG_CONFIG_HOME="$work/empty-config" XDG_STATE_HOME="$work/state" "$cc" themes </dev/null)
grep -Fq $'active\tsolar-custom' <<<"$themes_out" || fail "themes did not report active solar-custom from resolved-config.json"
grep -Fq $'available\ttokyonight' <<<"$themes_out" || fail "themes did not report available tokyonight from resolved-config.json"

# 2. keybinds reads directly from resolved-config.json even with no hotkeys.toml
kb_out=$(XDG_CONFIG_HOME="$work/empty-config" XDG_STATE_HOME="$work/state" "$cc" keybinds </dev/null)
grep -Fq $'Super Shift + Return\tPrimary Terminal' <<<"$kb_out" || fail "keybinds missing Primary Terminal from resolved-config.json"
grep -Fq $'Super + q\tClose Window' <<<"$kb_out" || fail "keybinds missing Close Window from resolved-config.json"

# 3. keybinds-palette reads directly from resolved-config.json
kbp_out=$(XDG_CONFIG_HOME="$work/empty-config" XDG_STATE_HOME="$work/state" "$cc" keybinds-palette </dev/null)
grep -Fq $'Super Shift + Return\tPrimary Terminal\tGeneral\tspawn\tghostty\tSuper+Shift+Return' <<<"$kbp_out" || fail "keybinds-palette mismatch: $kbp_out"

# 4. AppearanceModel.qml declares and watches resolvedConfigPath
grep -Fq 'resolvedConfigPath: root.stateHome + "/dwm-oomaya/resolved-config.json"' "$repo_root/quickshell/appearance/AppearanceModel.qml" || fail "AppearanceModel.qml missing resolvedConfigPath"
grep -Fq 'root.resolvedConfigPath' "$repo_root/quickshell/appearance/AppearanceModel.qml" || fail "AppearanceModel.qml not watching resolvedConfigPath"

printf 'Quickshell resolved-config.json subscription: PASS\n'
