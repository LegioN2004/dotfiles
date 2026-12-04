#!/usr/bin/env bash
set -euo pipefail

# Audited against /var/log/pacman.log (2026-11-08 ML4W install) and pactree -r.
# Keeps KDE Plasma intact and retains shared utilities used by i3/terminal
# (rofi, kitty, xclip, brightnessctl, network-manager-applet, eza, fastfetch, fonts).

ML4W_REMOVE_PKGS=(
  hyprland
  hyprpaper
  hyprlock
  hypridle
  hyprpicker
  hyprsunset
  hyprshutdown
  hyprpolkitagent
  xdg-desktop-portal-hyprland
  waybar
  swaync
  quickshell
  matugen
  awww
  nwg-displays
  nwg-look
  qt6ct
  grim
  slurp
  cliphist
  uwsm
  loupe
  nautilus
  gnome-text-editor
  polkit-gnome
  udiskie
  blueman
  vlc
  figlet
  gum
  tesseract-data-eng
  gnome-themes-extra
  tumbler
  python-pipx
  python-pip
  waterfox-bin
  zen-browser-bin
)

# Filter to only currently installed packages so pacman -Rns never aborts
TO_REMOVE=()
for pkg in "${ML4W_REMOVE_PKGS[@]}"; do
  if pacman -Qq "$pkg" >/dev/null 2>&1; then
    TO_REMOVE+=("$pkg")
  fi
done

if [ "${#TO_REMOVE[@]}" -gt 0 ]; then
  echo "==> Removing ML4W / Hyprland packages (${#TO_REMOVE[@]})..."
  sudo pacman -Rns "${TO_REMOVE[@]}"
else
  echo "==> No ML4W / Hyprland packages left to remove."
fi

# Remove extra font folders copied directly to /usr/share/fonts by ML4W setup/_fonts.sh
for fdir in FiraCode Fira_Sans Material-Icons; do
  if [ -d "/usr/share/fonts/$fdir" ]; then
    echo "==> Removing ML4W font folder /usr/share/fonts/$fdir..."
    sudo rm -rf "/usr/share/fonts/$fdir"
  fi
done
sudo fc-cache -f >/dev/null 2>&1 || true

# Minimal packages for i3wm, Doom Emacs, Fish, and Neovim/Zsh
MINIMAL_INSTALL_PKGS=(
  i3-wm
  i3lock
  xss-lock
  polybar
  picom
  dunst
  feh
  maim
  xdotool
  emacs
  fish
  zoxide
  tree-sitter-cli
  ttf-jetbrains-mono-nerd
)

echo "==> Installing minimal i3wm, Emacs, Fish, and CLI packages..."
sudo pacman -S --needed "${MINIMAL_INSTALL_PKGS[@]}"

echo "==> Installing Floorp browser from AUR..."
yay -S --needed floorp-bin

# Clean up any leftover orphaned dependencies and uninstalled package caches
ORPHANS=$(pacman -Qdtq || true)
if [ -n "$ORPHANS" ]; then
  echo "==> Removing orphaned dependencies..."
  sudo pacman -Rns $ORPHANS
fi
sudo pacman -Sc --noconfirm || true
yay -Sc --noconfirm || true

# Sync Doom Emacs now that emacs is installed
if [ -x "$HOME/.config/emacs/bin/doom" ]; then
  echo "==> Running doom sync..."
  "$HOME/.config/emacs/bin/doom" sync
fi

echo "==> Done! KDE Plasma remains intact; select 'i3' or 'Plasma' at your login screen."

