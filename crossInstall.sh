#!/usr/bin/env bash
set -euo pipefail

# Unified cross-distro Linux bootstrap script for LegioN2004's dotfiles.
# - On Arch / EndeavourOS (default): installs pacman + AUR (yay) packages,
#   stows all configs, sets up Doom Emacs, and configures Zsh.
# - On any other Linux distro (Ubuntu/Debian, Fedora, NixOS) or with `--nix`:
#   delegates to nix/.config/nix/setup-nix.sh for a distro-agnostic Nix setup.
#
# Usage:
#   ./crossInstall.sh          # Auto-detect (Arch pacman+yay, or Nix elsewhere)
#   ./crossInstall.sh --nix    # Force portable Nix setup on any Linux distro
#   ./crossInstall.sh --arch   # Force Arch pacman+yay setup

DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
STOW_PKGS=(zsh fish kitty nvim doom i3 polybar picom rofi dunst tmux nix brave)

MODE="auto"
for arg in "$@"; do
  case "$arg" in
    --nix)  MODE="nix" ;;
    --arch) MODE="arch" ;;
    -h|--help)
      sed -n '4,14p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg (use --nix, --arch, or --help)" >&2
      exit 1
      ;;
  esac
done

if [ "$MODE" = "auto" ]; then
  if [ ! -f /etc/NIXOS ] && command -v pacman >/dev/null 2>&1; then
    MODE="arch"
  else
    MODE="nix"
  fi
fi

if [ "$MODE" = "nix" ]; then
  echo "==> Running portable Nix bootstrap ($DOTFILES_DIR/nix/.config/nix/setup-nix.sh)..."
  exec bash "$DOTFILES_DIR/nix/.config/nix/setup-nix.sh"
fi

if [ "$EUID" -eq 0 ]; then
  echo "Run ./crossInstall.sh as your normal user (it calls sudo where needed, and makepkg/yay must not run as root)." >&2
  exit 1
fi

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
  xsecurelock
  xss-lock
  xorg-xset
  polybar
  picom
  dunst
  rofi
  feh
  mpv
  maim
  flameshot
  xdotool
  xclip
  wl-clipboard
  playerctl
  brightnessctl
  blueman
  bluetui
  network-manager-applet
  nm-connection-editor
  python-i3ipc
  python-gobject
  pavucontrol
  kwallet-pam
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
  brave-origin-bin
  visual-studio-code-bin
  antigravity-ide
  localsend-bin
  freedownloadmanager
  vicinae-bin
  kiview
  boomer-git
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

# Symlink all dotfiles via GNU Stow
echo "==> Stowing dotfiles from $DOTFILES_DIR (${STOW_PKGS[*]})..."
cd "$DOTFILES_DIR"
stow -t "$HOME" --restow "${STOW_PKGS[@]}"

# Prevent D-Bus from auto-launching dunst inside KDE Plasma (i3 launches dunst directly)
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user mask dunst.service >/dev/null 2>&1 || true
fi

# Bootstrap Tmux Plugin Manager (TPM) & resurrect plugins
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
  echo "==> Cloning Tmux Plugin Manager (TPM)..."
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
if [ ! -e "$HOME/.config/tmux/plugins" ]; then
  mkdir -p "$HOME/.config/tmux"
  ln -s "$HOME/.tmux/plugins" "$HOME/.config/tmux/plugins"
fi
if [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]; then
  echo "==> Installing tmux plugins..."
  TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$HOME/.tmux/plugins/tpm/bin/install_plugins" || true
fi

# Bootstrap Doom Emacs
if [ ! -d "$HOME/.config/emacs" ]; then
  echo "==> Cloning Doom Emacs..."
  git clone --depth 1 --recursive https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
elif [ ! -d "$HOME/.config/emacs/sources/doom+/modules" ]; then
  echo "==> Initializing Doom Emacs modules submodule..."
  git -C "$HOME/.config/emacs" submodule update --init --recursive --depth 1 || true
fi
if [ -x "$HOME/.config/emacs/bin/doom" ]; then
  echo "==> Running doom sync --env..."
  "$HOME/.config/emacs/bin/doom" sync --env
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

echo "==> Setup complete!"
