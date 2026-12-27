#!/bin/bash
# Omarchy theme-set hook: give OmaCalendar the active theme's colors with a
# see-through background. Themes without background_opacity stay solid.
# OmaCalendar reads the result through OMACALENDAR_OMARCHY_THEME_DIR.
THEME="$HOME/.local/state/omarchy/current/theme"
TARGET="$HOME/.local/state/omacalendar-theme"

[[ -f $THEME/colors.toml ]] || exit 0
mkdir -p "$TARGET"

opacity=$(sed -nE 's/^background_opacity *= *"([0-9.]+)".*/\1/p' "$THEME/colors.toml")

# The window and the calendar both paint "background", so each gets the share
# that adds up to the theme's opacity. "dark_background" is also the text on
# white buttons, so it gets the full value to stay readable.
read -r layer_alpha dark_alpha < <(LC_ALL=C awk -v opacity="${opacity:-1}" 'BEGIN {
  printf "%02x %02x\n", int((1 - sqrt(1 - opacity)) * 255 + 0.5), int(opacity * 255 + 0.5)
}')

sed -E \
  -e "s/^(background *= *\")#([0-9A-Fa-f]{6})\"/\1#$layer_alpha\2\"/" \
  -e "s/^(dark_background *= *\")#([0-9A-Fa-f]{6})\"/\1#$dark_alpha\2\"/" \
  "$THEME/colors.toml" >"$TARGET/colors.toml"
cp "$THEME/shell.toml" "$TARGET/shell.toml" 2>/dev/null || true
