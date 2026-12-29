#!/bin/bash
# Personal Omarchy 4 setup. Idempotent: safe to re-run after pulling dotfiles.
# Overwrites ~/.config/omarchy/shell.json, so make bar changes in the repo.
set -eEo pipefail

export DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
OMA="$DOTFILES/korriban/"
CFG="$OMA/config"

# safe symlink: back up an existing real file/dir once, then link
# make sure to create a destination if doesn't exist
link() {
  local src=$1 dest=$2
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak"
  fi
  rm -rf "$dest"
  ln -s "$src" "$dest"
}

# append a line to a file once (idempotent bridge into Omarchy-managed configs)
ensure_line() {
  local line=$1 file=$2
  mkdir -p "$(dirname "$file")"
  grep -qxF "$line" "$file" 2>/dev/null || echo "$line" >>"$file"
}

# PREFLIGHT -------------------------------------------------------------------
# Anything that needs a human. Checked before the slow parts so a fresh machine
# stops in the first second instead of ten minutes into the AUR builds.
echo "Running preflight checks..."

# gh verifies the omacalendar release attestation in install.sh.
command -v gh >/dev/null || omarchy pkg add github-cli || true

if ! command -v gh >/dev/null; then
  echo "✗ github-cli is not installed and could not be installed automatically."
  echo "  Install it, then re-run this script."
  exit 1
fi

if ! gh auth status &>/dev/null; then
  echo "✗ GitHub CLI is not authenticated."
  echo "  Run:  gh auth login"
  echo "  Then re-run this script."
  exit 1
fi

echo "done!"

# CREATE DIRECTORIES -------------------------------------------------------------
echo "Creating user directories..."

mkdir -p ~/Engineering/
mkdir -p ~/Downloads/!Torrents/
mkdir -p ~/Pictures/Screenshots/
mkdir -p ~/Videos/ScreenRecordings/
mkdir -p ~/.config/user && touch ~/.config/user/.secrets

echo "done!"

# MANAGE PACKAGES -------------------------------------------------------------
echo "Install packages not shipped by Omarchy and remove unused Omarchy packages..."

bash "$OMA/install.sh" || echo "⚠ install.sh: some packages failed — continuing with config"

# ZSH INSTALLATION AND SETUP -------------------------------------------------------------

# Install oh-my-zsh
[ -d "$HOME/.oh-my-zsh" ] ||
  KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# Install plugins: p10k, zsh-autosuggestions, zsh-syntax-highlighting
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" 2>/dev/null || true
git clone https://github.com/zsh-users/zsh-autosuggestions \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" 2>/dev/null || true
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" 2>/dev/null || true

# Setup user .zshrc
link "$OMA/zsh/zshrc" ~/.zshrc

# PERSONAL BIN SCRIPTS -------------------------------------------------------------
mkdir -p ~/.local/bin
for script in "$OMA"/bin/*; do
  [ -f "$script" ] || continue
  link "$script" ~/.local/bin/"$(basename "$script")"
done

# APP CONFIGS -------------------------------------------------------------
mkdir -p ~/.config/omarchy/hooks/theme-set.d

# ALACRITTY
link "$CFG/alacritty/alacritty.toml" ~/.config/alacritty/alacritty.toml

# VESKTOP (discord client)
link "$CFG/vesktop/themes" ~/.config/vesktop/themes

VENCORD_SETTINGS=~/.config/vesktop/settings/settings.json
mkdir -p "$(dirname "$VENCORD_SETTINGS")"
[ -s "$VENCORD_SETTINGS" ] || echo '{}' >"$VENCORD_SETTINGS"
if jq '.enabledThemes = ["system24-frosted-glass.theme.css"] | .transparent = true | .useQuickCss = true' \
  "$VENCORD_SETTINGS" >"$VENCORD_SETTINGS.new"; then
  mv "$VENCORD_SETTINGS.new" "$VENCORD_SETTINGS"
else
  rm -f "$VENCORD_SETTINGS.new"
  echo "⚠ could not turn on the Vesktop theme, do it in Vencord's settings"
fi

link "$CFG/omarchy/hooks/theme-set.d/vesktop-user.sh" \
  ~/.config/omarchy/hooks/theme-set.d/vesktop-user.sh

# BEEPER
mkdir -p ~/.config/BeeperTexts
cp --remove-destination "$CFG/beeper/custom.css" ~/.config/BeeperTexts/custom.css

# OMACALENDAR (theme colors with a see-through background)
link "$CFG/environment.d/omacalendar.conf" ~/.config/environment.d/omacalendar.conf
link "$CFG/omarchy/hooks/theme-set.d/omacalendar-user.sh" \
  ~/.config/omarchy/hooks/theme-set.d/omacalendar-user.sh

# RSLSYNC
link "$CFG/rslsync" ~/.config/rslsync

if id rslsync &>/dev/null; then
  sudo usermod -aG "$(id -gn)" rslsync || true
  sudo usermod -aG rslsync "$USER" || true
  mkdir -p "$HOME/.rslsync"
  sudo chmod g+rw "$HOME/.rslsync/" || true
  if systemctl --user list-unit-files 2>/dev/null | grep -q '^rslsync\.service'; then
    systemctl --user enable --now rslsync || true
  else
    echo "ℹ rslsync has no --user unit; skipping user service (check 'systemctl status rslsync' for a system unit)"
  fi
else
  echo "⚠ rslsync user not found — package likely didn't install; skipping Resilio setup"
fi

# NVIM
link "$CFG/nvim" ~/.config/nvim
link "$CFG/omarchy/hooks/theme-set.d/nvim-user.sh" \
  ~/.config/omarchy/hooks/theme-set.d/nvim-user.sh

# TMUX
link "$CFG/tmux/user.conf" ~/.config/tmux/user.conf
ensure_line "source-file ~/.config/tmux/user.conf" ~/.config/tmux/tmux.conf

link "$CFG/omarchy/hooks/theme-set.d/tmux-user.sh" \
  ~/.config/omarchy/hooks/theme-set.d/tmux-user.sh

# tpm + plugins
TPM_DIR=~/.config/tmux/plugins/tpm
[ -d "$TPM_DIR/.git" ] || { rm -rf "$TPM_DIR"; git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"; }
tmux new-session -d -s __tpm_install 2>/dev/null || true
"$TPM_DIR/bin/install_plugins" || true
tmux kill-session -t __tpm_install 2>/dev/null || true

# HYPRLAND -------------------------------------------------------------
link "$CFG/hypr/user.lua" ~/.config/hypr/user.lua
ensure_line 'require("hypr.user")' ~/.config/hypr/hyprland.lua

# OMARCHY SHELL -------------------------------------------------------------
# Left over from before the frosted glass theme had its own repos. shell.toml
# would override every theme.
[ -L ~/.config/omarchy/shell.toml ] && rm ~/.config/omarchy/shell.toml
rm -rf ~/.config/omarchy/plugins/simun.floating-bar ~/.config/omarchy/plugins/simun.osd

if [ -d "$CFG/omarchy/plugins" ]; then
  mkdir -p ~/.config/omarchy/plugins
  for plugin in "$CFG"/omarchy/plugins/*/; do
    [ -d "$plugin" ] || continue
    name="$(basename "$plugin")"
    rm -rf ~/.config/omarchy/plugins/"$name"
    cp -a "$plugin" ~/.config/omarchy/plugins/"$name"
    echo "plugin copied: $name"
  done
fi

# FROSTED GLASS THEME -------------------------------------------------------------
# Installs the theme, its Catppuccin variant, the floating bar, the OSD and Flea.
# Runs before shell.json is copied, because it changes that file too.
THEMES=~/.config/omarchy/themes
THEME_REPO=https://raw.githubusercontent.com/Struki84/omarchy-frosted-glass-theme/HEAD
use_theme="frosted-glass"

# Running this again keeps the theme you were using.
if [ -d "$THEMES/frosted-glass-catppuccin" ]; then
  use_theme=$(cat ~/.local/state/omarchy/current/theme.name 2>/dev/null || echo "frosted-glass")
fi
for theme in frosted-glass frosted-glass-catppuccin; do
  [ -d "$THEMES/$theme/.git" ] || continue
  git -C "$THEMES/$theme" pull --ff-only --quiet || echo "⚠ could not update the $theme theme"
done

omarchy-shell -q shell rescanPlugins || true
if [ -f "$THEMES/frosted-glass/setup.sh" ]; then
  bash "$THEMES/frosted-glass/setup.sh" --flea --catppuccin || echo "⚠ frosted glass setup failed — continuing"
else
  bash <(curl -fsSL "$THEME_REPO/setup.sh") --flea --catppuccin || echo "⚠ frosted glass setup failed — continuing"
fi

# --catppuccin installs the variant but also switches to it.
omarchy theme set "$use_theme" || true

[ -e ~/.config/omarchy/shell.json ] && [ ! -e ~/.config/omarchy/shell.json.bak ] && cp ~/.config/omarchy/shell.json ~/.config/omarchy/shell.json.bak
cp -f "$CFG/omarchy/shell.json" ~/.config/omarchy/shell.json
echo "shell.json copied to ~/.config/omarchy/"

link "$CFG/omarchy/scripts" ~/.config/omarchy/scripts

# WIP -------------------------------------------------------------

# --- Git identity ------------------------------------------------------------
git config --global user.email simun.strukan@gmail.com
git config --global user.name "Simun Strukan"

# --- Hiding unneeded apps from the launcher ---------------------------------
mkdir -p ~/.local/share/applications/hidden/
cp "$OMA/applications/hidden/rtng-bookmark-editor.desktop" ~/.local/share/applications/hidden/
cp "$OMA/applications/hidden/winetricks.desktop" ~/.local/share/applications/hidden/

update-desktop-database ~/.local/share/applications

# --- Styling GTK ui and icons ----------------------------------------------

link "$CFG/omarchy/hooks/theme-set.d/gtk-user.sh" \
  ~/.config/omarchy/hooks/theme-set.d/gtk-user.sh
bash "$CFG/omarchy/hooks/theme-set.d/gtk-user.sh" || true

# GTK4 apps such as Disks ignore the GTK theme setting and read this folder
GTK4_THEME=/usr/share/themes/Flat-Remix-GTK-Blue-Darkest/libadwaita
if [ -d "$GTK4_THEME" ]; then
  link "$GTK4_THEME/assets" ~/.config/gtk-4.0/assets
  link "$GTK4_THEME/gtk.css" ~/.config/gtk-4.0/gtk.css
fi

# for setting global editor
for line in EDITOR=nvim VISUAL=nvim; do
  grep -qxF "$line" /etc/environment || echo "$line" | sudo tee -a /etc/environment >/dev/null
done

# APPLY -------------------------------------------------------------
if command -v hyprctl >/dev/null && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  hyprctl reload >/dev/null && hyprctl configerrors || true
fi
if command -v omarchy-restart-shell >/dev/null && [ -n "${WAYLAND_DISPLAY:-}" ]; then
  omarchy restart shell || true
fi

echo "Setup complete. Reboot once after the first run, so OmaCalendar picks up its colors."
