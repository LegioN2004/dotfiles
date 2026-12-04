# ❄️ Portable Nix Package Setup (`nix/`)

This directory lets you install the **exact same package set** on **any Linux distribution** (Arch, Ubuntu, Debian, Fedora) or **NixOS**, without distro-specific package names (`apt` vs `pacman` vs `dnf`).

## How Nix Works Here (3 Ways to Use It)

| Mode | Command | What It Does |
| :--- | :--- | :--- |
| **1. Full Install (any Linux)** | `~/dotfiles/nix/setup-nix.sh` | Installs Nix (if missing), enables unfree packages + flakes, installs everything in `packages.nix` into your user profile, stows dotfiles, and runs `doom sync`. |
| **2. Temporary `nix-shell`** | `nix-shell ~/dotfiles/nix/shell.nix` | Drops you into a shell with all tools from `packages.nix` available temporarily without permanently installing anything. Type `exit` to leave. |
| **3. NixOS (`configuration.nix`)** | `environment.systemPackages = import ~/dotfiles/nix/packages.nix pkgs;` | Directly reuses the exact same `packages.nix` list as system packages on NixOS (or import `nixosModules.packages` from `flake.nix`). |

## Files
- [`packages.nix`](./packages.nix): Single source of truth for all packages (shells, editors, dev tools, i3wm utilities, browsers, Nerd Fonts).
- [`shell.nix`](./shell.nix): `nix-shell` environment using `packages.nix`.
- [`default.nix`](./default.nix): Classic `nix-env -i -f default.nix` bundle.
- [`flake.nix`](./flake.nix): Modern Nix Flake (`nix profile install path:~/dotfiles/nix#default`, `nix develop`, and `nixosModules.packages`).
- [`setup-nix.sh`](./setup-nix.sh): One-step installer & dotfiles stow bootstrapper.

> [!NOTE]
> **Non-NixOS X11 / GPU note**: On non-NixOS distros (Arch, Ubuntu, Fedora), your host OS still manages the display server (`xorg-server`), login manager (`sddm`/`lightdm`), and kernel/GPU drivers; for GPU-accelerated Nix GUI binaries (`kitty`, browsers) on non-NixOS, either keep host `kitty`/`xorg-server` or wrap with `nixGL`. On NixOS, enable `services.xserver.windowManager.i3.enable = true;` in `/etc/nixos/configuration.nix`.
