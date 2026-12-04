#!/usr/bin/env bash
set -euo pipefail

# Arch Linux / EndeavourOS bootstrap script for LegioN2004's Linux dotfiles.
# Safe to re-run at any time (--needed skips already-installed packages).
# Designed to coexist with KDE Plasma without overwriting Plasma settings.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

BASE_PKGS=(
  base-devel
  git
  stow
  curl
  wget
  unzip
  unrar
  jq
  rsync
  cmake
  libtool
  libvterm
  inotify-tools
)

SHELL_TERM_PKGS=(
  zsh
  fish
  kitty
  tmux
)

EDITOR_DEV_PKGS=(
  neovim
  emacs
  tree-sitter-cli
  github-cli
  ghq
  jdk25-openjdk
  ripgrep
  fd
  fzf
  zoxide
  eza
  btop
  fastfetch
  htop
  tldr
  meld
)

I3_X11_PKGS=(
  xorg-server
  xorg-xinit
  xorg-xrandr
  xorg-xinput
  xorg-xkill
  i3-wm
  i3lock
  xss-lock
  polybar
  picom
  dunst
  rofi
  feh
  maim
  xdotool
  xclip
  wl-clipboard
  brightnessctl
  network-manager-applet
  nm-connection-editor
  python-i3ipc
  pavucontrol
)

FONT_PKGS=(
  ttf-jetbrains-mono-nerd
  ttf-firacode-nerd
  ttf-nerd-fonts-symbols
  otf-font-awesome
  woff2-font-awesome
  noto-fonts
  noto-fonts-emoji
  noto-fonts-cjk
)

REPO_APP_PKGS=(
  firefox
  zed
  timeshift
)

AUR_PKGS=(
  floorp-bin
  brave-bin
  visual-studio-code-bin
  antigravity-ide
  localsend-bin
  freedownloadmanager
)

echo "==> Installing official Arch repository packages..."
sudo pacman -Syu --needed \
  "${BASE_PKGS[@]}" \
  "${SHELL_TERM_PKGS[@]}" \
  "${EDITOR_DEV_PKGS[@]}" \
  "${I3_X11_PKGS[@]}" \
  "${FONT_PKGS[@]}" \
  "${REPO_APP_PKGS[@]}"

# Bootstrap yay if not already installed
if ! command -v yay >/dev/null 2>&1; then
  echo "==> Installing yay AUR helper..."
  TMP_YAY="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$TMP_YAY/yay-bin"
  (cd "$TMP_YAY/yay-bin" && makepkg -si --needed)
  rm -rf "$TMP_YAY"
fi

echo "==> Installing AUR packages..."
yay -S --needed "${AUR_PKGS[@]}"

# Symlink dotfiles with GNU Stow
if [ -d "$DOTFILES_DIR" ]; then
  echo "==> Stowing dotfiles from $DOTFILES_DIR..."
  cd "$DOTFILES_DIR"
  stow -t "$HOME" zsh fish kitty nvim doom i3 polybar picom rofi dunst tmux
  mkdir -p "$HOME/.local/bin"
  ln -sf "$DOTFILES_DIR/bin/.local/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
  ln -sf "$DOTFILES_DIR/bin/.local/bin/tmux-cht.sh" "$HOME/.local/bin/tmux-cht.sh"
fi

# Prevent D-Bus from auto-launching dunst inside KDE Plasma (i3 launches dunst directly)
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user mask dunst.service >/dev/null 2>&1 || true
fi

# Bootstrap Doom Emacs
if [ ! -d "$HOME/.config/emacs" ]; then
  echo "==> Cloning Doom Emacs..."
  git clone --depth 1 https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
fi
if [ -x "$HOME/.config/emacs/bin/doom" ]; then
  echo "==> Running doom sync..."
  "$HOME/.config/emacs/bin/doom" sync
fi

# Set Zsh as default login shell if needed
if command -v zsh >/dev/null 2>&1; then
  ZSH_PATH="$(command -v zsh)"
  CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7 || true)"
  if [ "$CURRENT_SHELL" != "$ZSH_PATH" ]; then
    echo "==> Setting default login shell to $ZSH_PATH..."
    chsh -s "$ZSH_PATH" || true
  fi
fi

# Clean orphaned packages and old caches
ORPHANS=$(pacman -Qdtq || true)
if [ -n "$ORPHANS" ]; then
  echo "==> Removing orphaned dependencies..."
  sudo pacman -Rns $ORPHANS
fi
sudo pacman -Sc --noconfirm || true
yay -Sc --noconfirm || true

echo "==> Arch Linux setup complete!"
