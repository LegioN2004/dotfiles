#!/usr/bin/env bash
set -euo pipefail

# Cross-distro Nix bootstrap script for LegioN2004's dotfiles (Stow-managed).
# Works on Arch, Ubuntu/Debian, Fedora, and NixOS.
# Installs Nix (if missing), installs the portable package bundle from
# dotfiles/nix/.config/nix, and symlinks everything cleanly with GNU Stow.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
NIX_DIR="$DOTFILES_DIR/nix/.config/nix"
STOW_PKGS=(zsh fish kitty nvim doom i3 polybar picom rofi dunst tmux nix brave)

echo "==> Checking environment..."
if [ -f /etc/NIXOS ]; then
  IS_NIXOS=1
  echo "Detected NixOS."
else
  IS_NIXOS=0
  echo "Detected standard Linux distribution ($(grep -E '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '"' || uname -s))."
fi

# 1. Install Nix if not present (non-NixOS)
if ! command -v nix >/dev/null 2>&1; then
  if [ "$IS_NIXOS" -eq 1 ]; then
    echo "Error: 'nix' command not found on NixOS." >&2
    exit 1
  fi
  echo "==> Installing Nix (with flakes enabled) via Determinate Systems installer..."
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

  # Load nix into current shell session
  if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    # shellcheck disable=SC1091
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  elif [ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]; then
    # shellcheck disable=SC1091
    . "$HOME/.nix-profile/etc/profile.d/nix.sh"
  fi
fi

# 2. Install packages (also provides `stow` on fresh machines)
if [ "$IS_NIXOS" -eq 1 ]; then
  cat <<EOF

==> On NixOS, system packages & X11/i3wm services belong in /etc/nixos/configuration.nix.
Add the following to your /etc/nixos/configuration.nix (or flake.nix):

  nixpkgs.config.allowUnfree = true;
  services.xserver.enable = true;
  services.xserver.windowManager.i3.enable = true;
  programs.zsh.enable = true;
  programs.fish.enable = true;
  environment.systemPackages = import $NIX_DIR/packages.nix pkgs;

You can also install the user bundle directly with:
  NIXPKGS_ALLOW_UNFREE=1 nix profile install --impure "path:$NIX_DIR#default"

EOF
else
  echo "==> Installing portable Nix package bundle into user profile..."
  export NIXPKGS_ALLOW_UNFREE=1
  if nix --extra-experimental-features "nix-command flakes" profile list >/dev/null 2>&1; then
    nix --extra-experimental-features "nix-command flakes" profile install --impure "path:$NIX_DIR#default"
  else
    nix-env -i -f "$NIX_DIR/default.nix"
  fi
fi

# 3. Refresh font cache for Nix-installed fonts
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f >/dev/null 2>&1 || true
fi

# 4. Symlink all dotfiles (including ~/.config/nix and ~/.config/nixpkgs) via GNU Stow
if command -v stow >/dev/null 2>&1 && [ -d "$DOTFILES_DIR" ]; then
  echo "==> Stowing dotfiles (${STOW_PKGS[*]})..."
  cd "$DOTFILES_DIR"
  stow -t "$HOME" --restow "${STOW_PKGS[@]}"
else
  echo "Warning: 'stow' not found or $DOTFILES_DIR missing; run 'stow ${STOW_PKGS[*]}' manually." >&2
fi

# 5. Bootstrap Tmux Plugin Manager (TPM) & resurrect plugins
if [ ! -d "$HOME/.tmux/plugins/tpm" ] && command -v git >/dev/null 2>&1; then
  echo "==> Cloning Tmux Plugin Manager (TPM)..."
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
fi
if [ ! -e "$HOME/.config/tmux/plugins" ]; then
  mkdir -p "$HOME/.config/tmux"
  ln -s "$HOME/.tmux/plugins" "$HOME/.config/tmux/plugins"
fi
if [ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ] && command -v tmux >/dev/null 2>&1; then
  echo "==> Installing tmux plugins..."
  TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$HOME/.tmux/plugins/tpm/bin/install_plugins" || true
fi

# 6. Bootstrap Doom Emacs
if [ ! -d "$HOME/.config/emacs" ] && command -v git >/dev/null 2>&1; then
  echo "==> Cloning Doom Emacs..."
  git clone --depth 1 --recursive https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
elif [ -d "$HOME/.config/emacs/.git" ] && [ ! -d "$HOME/.config/emacs/sources/doom+/modules" ] && command -v git >/dev/null 2>&1; then
  echo "==> Initializing Doom Emacs modules submodule..."
  git -C "$HOME/.config/emacs" submodule update --init --recursive --depth 1 || true
fi
if [ -x "$HOME/.config/emacs/bin/doom" ] && command -v emacs >/dev/null 2>&1; then
  echo "==> Running doom sync --env..."
  "$HOME/.config/emacs/bin/doom" sync --env
fi

cat <<EOF

==> Nix setup complete! All configs are stowed into ~/.config/nix and ~/.config/nixpkgs.
Useful commands:
  • Enter temporary shell without installing: nix-shell ~/.config/nix/shell.nix
  • Update Nix packages (flake):              cd ~/.config/nix && nix flake update && NIXPKGS_ALLOW_UNFREE=1 nix profile upgrade --impure legion-dotfiles-env
  • Note on non-NixOS GUI apps (Kitty/i3):    Keep host Xorg/i3/kitty or wrap Nix OpenGL apps with nixGL if needed.
EOF
