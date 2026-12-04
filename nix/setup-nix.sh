#!/usr/bin/env bash
set -euo pipefail

# Cross-distro Nix bootstrap script for LegioN2004's dotfiles.
# Works on Arch, Ubuntu/Debian, Fedora, and NixOS.
# Installs Nix (if missing), enables flakes + unfree packages, installs the
# portable package bundle from ~/dotfiles/nix, and stows dotfiles.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
NIX_DIR="$DOTFILES_DIR/nix"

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

# 2. Ensure flakes & unfree packages are enabled for the user
mkdir -p "$HOME/.config/nix" "$HOME/.config/nixpkgs"
if ! grep -qs "experimental-features" "$HOME/.config/nix/nix.conf" 2>/dev/null; then
  echo "experimental-features = nix-command flakes" >> "$HOME/.config/nix/nix.conf"
fi
if [ ! -f "$HOME/.config/nixpkgs/config.nix" ]; then
  echo "{ allowUnfree = true; }" > "$HOME/.config/nixpkgs/config.nix"
fi

# 3. Install packages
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

# 4. Refresh font cache for Nix-installed fonts
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f >/dev/null 2>&1 || true
fi

# 5. Stow dotfiles
if command -v stow >/dev/null 2>&1 && [ -d "$DOTFILES_DIR" ]; then
  echo "==> Stowing dotfiles from $DOTFILES_DIR..."
  cd "$DOTFILES_DIR"
  stow -t "$HOME" zsh fish kitty nvim doom i3 polybar picom rofi dunst tmux
  mkdir -p "$HOME/.local/bin"
  ln -sf "$DOTFILES_DIR/bin/.local/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
  ln -sf "$DOTFILES_DIR/bin/.local/bin/tmux-cht.sh" "$HOME/.local/bin/tmux-cht.sh"
fi

# 6. Bootstrap Doom Emacs
if [ ! -d "$HOME/.config/emacs" ] && command -v git >/dev/null 2>&1; then
  echo "==> Cloning Doom Emacs..."
  git clone --depth 1 https://github.com/doomemacs/doomemacs "$HOME/.config/emacs"
fi
if [ -x "$HOME/.config/emacs/bin/doom" ] && command -v emacs >/dev/null 2>&1; then
  echo "==> Running doom sync..."
  "$HOME/.config/emacs/bin/doom" sync
fi

cat <<EOF

==> Nix setup complete!
Useful commands:
  • Enter temporary shell without installing: nix-shell $NIX_DIR/shell.nix
  • Update Nix packages (flake):              cd $NIX_DIR && nix flake update && NIXPKGS_ALLOW_UNFREE=1 nix profile upgrade --impure legion-dotfiles-env
  • Note on non-NixOS GUI apps (Kitty/i3):    Host OpenGL drivers are used automatically by NixOS; on Arch/Ubuntu/Fedora, keep your host Xorg/i3/kitty or use nixGL if OpenGL apps need GPU passthrough.
EOF
