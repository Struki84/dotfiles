#!/bin/bash
# Omarchy theme-set hook: give Vesktop the active theme's opacity through its
# Quick CSS, which it reloads live. Themes without background_opacity get a
# solid window. The rest of your Quick CSS is kept.
COLORS="$HOME/.local/state/omarchy/current/theme/colors.toml"
QUICK_CSS="$HOME/.config/vesktop/settings/quickCss.css"

[[ -f $COLORS ]] || exit 0
mkdir -p "$(dirname "$QUICK_CSS")"
touch "$QUICK_CSS"

opacity=$(sed -nE 's/^background_opacity *= *"([0-9.]+)".*/\1/p' "$COLORS")
own_css=$(sed '/^\/\* omarchy-opacity begin/,/^\/\* omarchy-opacity end/d' "$QUICK_CSS")

# Written in place, because Vesktop stops watching a file that gets replaced.
{
  [[ -z $own_css ]] || printf '%s\n' "$own_css"
  echo "/* omarchy-opacity begin */"
  echo ":root { --glass-opacity: ${opacity:-1}; }"
  [[ -n $opacity ]] || echo "html:root { background: #0d0d0d !important; }"
  echo "/* omarchy-opacity end */"
} >"$QUICK_CSS"
