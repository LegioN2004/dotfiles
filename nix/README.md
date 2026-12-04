# ❄️ Portable Nix Package Setup (`nix/`) — Managed with GNU Stow

This Stow package (`stow nix`) symlinks your Nix configuration directly into `~/.config/nix/` and `~/.config/nixpkgs/` so you get the **exact same package set** on **any Linux distribution** (Arch, Ubuntu, Debian, Fedora) or **NixOS**, without distro-specific package names (`apt` vs `pacman` vs `dnf`).

## How Nix Works Here (3 Ways to Use It)

| Mode | Command | What It Does |
| :--- | :--- | :--- |
| **1. Full Install (any Linux)** | `~/.config/nix/setup-nix.sh` *(or `~/dotfiles/nix/.config/nix/setup-nix.sh`)* | Installs Nix (if missing), installs everything in `packages.nix` into your user profile, runs `stow` for all dotfiles (including `nix`), and runs `doom sync`. |
| **2. Temporary `nix-shell`** | `nix-shell ~/.config/nix/shell.nix` | Drops you into a shell with all tools from `packages.nix` available temporarily without permanently installing anything. Type `exit` to leave. |
| **3. NixOS (`configuration.nix`)** | `environment.systemPackages = import ~/.config/nix/packages.nix pkgs;` | Directly reuses the exact same `packages.nix` list as system packages on NixOS (or import `nixosModules.packages` from `flake.nix`). |

## Stow Layout
- `nix/.config/nix/nix.conf` → `~/.config/nix/nix.conf` (enables `nix-command flakes`)
- `nix/.config/nixpkgs/config.nix` → `~/.config/nixpkgs/config.nix` (enables `allowUnfree`)
- `nix/.config/nix/packages.nix` → `~/.config/nix/packages.nix` (shared package list)
- `nix/.config/nix/shell.nix` → `~/.config/nix/shell.nix` (`nix-shell` environment)
- `nix/.config/nix/default.nix` → `~/.config/nix/default.nix` (`nix-env` bundle)
- `nix/.config/nix/flake.nix` → `~/.config/nix/flake.nix` (`nix profile` / `nixosModules`)
- `nix/.config/nix/setup-nix.sh` → `~/.config/nix/setup-nix.sh` (bootstrap script)

> [!NOTE]
> **Non-NixOS X11 / GPU note**: On non-NixOS distros (Arch, Ubuntu, Fedora), your host OS still manages the display server (`xorg-server`), login manager (`sddm`/`lightdm`), and kernel/GPU drivers; for GPU-accelerated Nix GUI binaries (`kitty`, browsers) on non-NixOS, either keep host `kitty`/`xorg-server` or wrap with `nixGL`. On NixOS, enable `services.xserver.windowManager.i3.enable = true;` in `/etc/nixos/configuration.nix`.
