# 📋 Dotfiles Change History & Rationale (`linux` branch)

This document records, in chronological order, the major changes made to this `dotfiles` directory on the `linux` branch and the reasoning behind each change.

---

## 📑 Chronological Timeline

1. **Aug–Sep 2022 — Foundation & GNU Stow Structure**
2. **Jan–Jul 2023 — i3wm X11 Rice, Hyprland Experiments & `crossInstall.sh`**
3. **Aug–Dec 2023 — Neovim LSP/Lazy Setup & Shell Refinements**
4. **2024–2025 — Input Method (`fcitx5`), Power (`tlp`), and Repo Cleanup**
5. **Mar–Aug 2026 — Tailscale, Tmux Sessionizer/Resurrect, Btop & Neovim Refactor**
6. **Nov 8, 2026 — ML4W Hyprland Installation Side Effects (External to Repo)**
7. **Nov 11–14, 2026 — Initial macOS-to-Linux Shell Sync & Alacritty Removal**
8. **Dec 4, 2026 — ML4W/Hyprland Removal, i3wm Restoration, Doom Emacs & Neovim Sync, Shell Guarding, and KDE Plasma Preservation**

---

## 1. Aug–Sep 2022 — Foundation & GNU Stow Structure
- **What changed**: Initial repository setup (`bf680de` onward) with GNU Stow package layout, `.stow-local-ignore`, `.gitignore`, base Vim/Tmux/Zsh configurations, and helper scripts.
- **Why**: To manage dotfiles modularly across machines via symlinks without manual file copying.

---

## 2. Jan–Jul 2023 — i3wm X11 Rice, Hyprland Experiments & `crossInstall.sh`
- **What changed**:
  - Added full X11 window manager stack: `i3/`, `polybar/`, `picom/`, `rofi/`, `dunst/`, `sxhkd/`, `herbstluftwm/`, `feh` wallpaper cycler (`watch`), and `alternating_layouts.py` (`49fa35b`).
  - Experimented with `hyprland/` and `waybar/` (`5e3546f`, `a200ee4`).
  - Migrated Neovim plugin management from Packer to `lazy.nvim` (`cd86ae1`), added Neorg/Orgmode experiments (`8acfe44`, `f053af8`), and added laptop scripts (`scripts-laptop/` including TLP, fail2ban, keyd, monitor switching).
  - Added `crossInstall.sh` (`d0b7725`) for Arch and Debian setup.
- **Why**: Built a complete keyboard-driven tiling workflow for Arch Linux laptops while testing Wayland (`Hyprland`) alongside X11 (`i3wm`).

---

## 3. Aug–Dec 2023 — Neovim LSP/Lazy Setup & Shell Refinements
- **What changed**: Configured Neovim LSP/Mason setup (`4b808ec`, `b8bfcc5`), Emacs/Polybar tweaks (`f900217`), and Fish shell FZF + vi-mode bindings (`dacc8f1`).
- **Why**: Replaced VS Code/IDE workflows with a self-contained Neovim and Emacs editing environment.

---

## 4. 2024–2025 — Input Method, Laptop Power & Cleanup
- **What changed**: Removed conflicting/unnecessary tracked files (`263e8ba`), updated `.gitignore`, added `fcitx5/` (`5a6f773`), updated `tlp` configuration (`bf29be0`), and updated documentation (`20a015d`).
- **Why**: Improved laptop battery behavior, multilingual input support, and repository hygiene.

---

## 5. Mar–Aug 2026 — Tailscale, Tmux Sessionizer/Resurrect, Btop & Neovim Refactor
- **What changed**:
  - Added `tailscale/` notes/configs (`b231d71`).
  - Updated `tmux/` with `tmux-sessionizer`, `tmux-cht-*`, powerline settings, and `tmux-resurrect`/`continuum` (`d3b21df`–`ce985ea`).
  - Added `btop/` config (`8d81cd2`).
  - Refactored Neovim core/plugins (`lspconfig.lua`, `telescope.lua`, `auto-session.lua`, `auto-save.lua`, `keymaps.lua`, `treesitter` core updates in `01fab3a`–`b2c356c`).
- **Why**: Standardized project-switching workflows across tmux sessions and modernized Neovim plugin APIs.

---

## 6. Nov 8, 2026 — ML4W Hyprland Installation Side Effects
- **What happened**: Installed `com.ml4w.dotfiles.stable` (`mylinuxforwork/dotfiles`) on EndeavourOS alongside an existing KDE Plasma desktop.
- **Impact**:
  - Created `~/.mydotfiles/` and replaced `~/.bashrc`, `~/.zshrc`, `~/.Xresources`, `~/.gtkrc-2.0`, and `~/.config/{fish,kitty,gtk-3.0,gtk-4.0,xsettingsd,btop,rofi,hypr,waybar,...}` with ML4W symlinks/configs (overwriting KDE Plasma's `Catppuccin-Mocha-Standard-Lavender-Dark` GTK theme with `Adwaita`).
  - Installed ~35 extra packages (`hyprland`, `waybar`, `swaync`, `quickshell`, `matugen`, `awww`, `nwg-look`, `nwg-displays`, `qt6ct`, `grim`, `slurp`, `cliphist`, `uwsm`, `nautilus`, `loupe`, `gnome-text-editor`, `vlc`, `gum`, `figlet`, `blueman`, `udiskie`, etc.), custom binaries in `~/.local/bin/`, and icon themes (`Bibata-*`, `kora*`).

---

## 7. Nov 11–14, 2026 — Initial macOS-to-Linux Shell Sync (`2985db7`–`55d5a1a`)
- **What changed**:
  - Removed macOS-only files from `linux` (`iTerm2` plist, `Stats.plist`) and removed unused terminal configs (`alacritty/`, `wezterm/`).
  - Synced Fish (`8ms` `abbr`-based `config.fish`) and Zsh (Option A zero-framework `.zshrc` with daily cached `compinit` and `.zsh_git_aliases`) from `macos`, tailored for Kitty and Arch Linux.
  - Fixed `pnpm` and `nvm` Node.js PATH resolution in both Fish and Zsh (`55d5a1a`).
- **Why**: Brought macOS shell startup performance improvements to Linux while dropping legacy terminal configs.

---

## 8. Dec 4, 2026 — ML4W Removal, i3wm Restoration, Doom Emacs & Neovim Sync, Shell Guarding & KDE Preservation

### 8.1 Removed ML4W User-Space Clutter & Preserved KDE Plasma
- **What changed**:
  - Restored pre-ML4W backups from `~/.mydotfiles/backups/com.ml4w.dotfiles.stable/20261108_205858/` to `~/.bashrc`, `~/.gtkrc-2.0`, `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.config/xsettingsd`, and `~/.config/btop`.
  - Deleted `~/.mydotfiles/`, ML4W symlinks in `~` and `~/.config/`, ML4W binaries in `~/.local/bin/` (`elephant`, `ml4w-*`, `oh-my-posh`, `pywalfox`, `walker`), ML4W app data in `~/.local/share/`, and ML4W-installed icon themes (`Bibata-Modern-*`, `kora`, `kora-pgrey`).
  - Stopped and masked `swaync.service`, `blueman-applet.service`, and `dunst.service` in `systemd --user`, added `~/.config/autostart/blueman.desktop` (`Hidden=true`), and restarted `plasma-plasmashell.service` so KDE Plasma's native `org.kde.plasma.Notifications` and `bluedevil` Bluetooth stack own notifications and Bluetooth by default (while `i3` still launches `dunst` explicitly when in an X11 i3 session).
- **Why**: Undid all ML4W overrides—including `swaync` hijacking `org.freedesktop.Notifications` and `blueman` auto-starting over `bluedevil`—without touching KDE Plasma (`~/.config/kde*`, `plasma*`, `kwin*`, `kcminputrc`, `dolphinrc`, `konsolerc`, `Qogir-Light` cursor, `breeze-dark` icons, `Catppuccin-Mocha-Standard-Lavender-Dark` GTK theme).

### 8.2 Removed Hyprland/Waybar & Restored `i3wm` X11 Stack
- **What changed**:
  - Deleted `hyprland/` and `waybar/` directories from `~/dotfiles`.
  - Updated `i3/.config/i3/config`:
    - Switched `$term` from removed `alacritty` to `kitty`, and updated `ttrm` scratchpad from `st` to `kitty --class ttrm -e tmux`.
    - Replaced missing `/home/sunny/...` and `~/Downloads/i3-alternating-layout/...` paths with `~/.config/i3/autotiling/alternating_layouts.py` and `~/dotfiles/assets/wallpapers/wall_editied.jpg` (and updated `watch` to rotate `~/dotfiles/assets/wallpapers/*`).
    - Replaced `light` with `brightnessctl` (already installed), replaced `thunar` with `dolphin` (already installed with Plasma), updated `maim` screenshot directory creation, fixed `$ws0` typo to `$ws10`, enabled `dunst` and `polybar/launch.sh`, and commented out the uninstalled `bumblebee-status` bar block.
  - Updated `polybar/.config/polybar/config.ini` (`card = amdgpu_bl1`, `adapter = AC`) and `polybar/.config/polybar/launch.sh` (`-c "$HOME/.config/polybar/config.ini"`).
  - Updated `picom/.config/picom/picom.conf.main` to remove legacy `jonaburg`-only flags/options (`--experimental-backends`, `transition-*`, `round-borders`, `refresh-rate`), fix a double-comma syntax error, and use upstream `blur-method = "dual_kawase"`.
- **Why**: Made the original `i3wm` configuration runnable out of the box on this EndeavourOS AMD laptop without installing redundant apps (`alacritty`, `thunar`, `light`, `bumblebee-status`).

### 8.3 Synced Doom Emacs (`doom/`) from `origin/macos`
- **What changed**:
  - Added `doom/.config/doom/{init.el,config.el,packages.el}` from `origin/macos` (Corfu + Orderless, Vertico, Evil, `vterm` zero-padding + `<leader> o h` bottom toggle, Tree-sitter, `lsp-java`).
  - Updated `doom/.config/doom/config.el` to guard macOS `s-c`/`s-v`/`s-x` bindings behind `(when (eq system-type 'darwin) ...)` and detect Linux JDKs (`/usr/lib/jvm/default`) alongside macOS Homebrew/Zulu JDKs.
  - Cloned `doomemacs` to `~/.config/emacs` and stowed `doom` to `~/.config/doom`.
- **Why**: Brought the active macOS Doom Emacs workflow to Linux while keeping the config cross-platform.

### 8.4 Synced Neovim (`nvim/`) from `origin/macos`
- **What changed**:
  - Synced `tabline.lua` (custom devicons tabline), `core/init.lua`, conflict-free `core/keymaps.lua`, `terminalpop.lua` (persistent bottom terminal on `<space>/`), `harpoon.lua` (`<leader>1..4`, `<leader>hp`, `<leader>hn`), `snacks.lua` (`<leader>-` tree explorer, `<leader>bd`), `oil.lua` (`<leader>_` float), `auto-save.lua`, `debugging.lua`, `linting.lua`, and `telescope.lua`; deleted `nvim-tree.lua`.
  - Stowed `nvim` to `~/.config/nvim` and bootstrapped plugins via `nvim --headless` (`lazy.nvim` cloned and built `LuaSnip`, `telescope-fzf-native`, etc.).
- **Why**: Unified Linux Neovim UX and keymaps with the `macos` branch.

### 8.5 Adapted Zsh & Fish from `origin/macos` for Linux
- **What changed**:
  - Updated `zsh/.zshrc`: added `typeset -gU path`, `reloadzsh()` + `TRAPUSR1` live reload, fixed `allFolders`/`folders`/`ff` subshell syntax (`$(...)`), replaced Hyprland/Nautilus aliases with `i3config`/`polybarconfig`/`picomconfig`/`kittyconfig`/`doomconfig` and `ex="dolphin &"`, and guarded optional tools (`fzf`, `zoxide`, `eza`, `prompt pure` with a two-line fallback `PROMPT` placing the directory above `❯`, Arch `zsh-autosuggestions`/`zsh-syntax-highlighting`).
  - Updated `fish/.config/fish/config.fish`: removed `hyprlconfig`/`waybarconf`/`grimblast`, added `doomconfig`, switched `ex` to `dolphin &`, and guarded `delta`/`trash`/`bat`/`lazygit`/`neovide`/`ranger` abbreviations so Fish works cleanly without installing unnecessary tools.
  - Symlinked `tmux-sessionizer` and `tmux-cht.sh` into `~/.local/bin/`.
- **Why**: Preserved macOS shell ergonomics and speed while preventing errors or broken builtins when optional CLI tools aren't installed.

### 8.6 Audited Arch Package Cleanup & Setup Script
- **What changed**: Added [`scripts-laptop/arch-cleanup-and-setup.sh`](../scripts-laptop/arch-cleanup-and-setup.sh) to remove the Nov 8 ML4W/Hyprland packages (`pacman -Rns`), remove `/usr/share/fonts/{FiraCode,Fira_Sans,Material-Icons}` copied by ML4W's `_fonts.sh`, and install minimal i3wm, Emacs, Fish, `zoxide`, and `tree-sitter-cli` (`pacman -S --needed`), followed by `doom sync`.
- **Why**: `pacman` requires interactive `sudo` authentication; providing an audited script prevents accidental removal of KDE Plasma or shared tools (`kitty`, `rofi`, `xclip`, `brightnessctl`, `network-manager-applet`, `eza`, Nerd Fonts).

### 8.7 Kitty Wayland/KWin Background Blur & Default Zsh Shell (Kitty, Tmux, Antigravity IDE)
- **What changed**:
  - Updated `kitty/.config/kitty/kitty.conf` to set `background_opacity 0.78`, `background_blur 32`, `font_family JetBrainsMono Nerd Font`, `shell zsh`, and removed the broken `symbol_map ... Symbols Nerd Font Mono` rule (which resolved to `Noto Sans Mono` on Arch Linux and turned Nerd Font / tmux Powerline glyphs into `_`).
  - Updated `tmux/.tmux.conf` to set `set -g default-shell /usr/bin/zsh` and guard TPM's path (`~/.tmux/plugins/tpm/tpm`) instead of hardcoded macOS `/Users/milinda/...`.
  - Updated `~/.config/Antigravity IDE/User/settings.json` to use `JetBrainsMono Nerd Font` and `"terminal.integrated.defaultProfile.linux": "zsh"`.
  - Updated `systemd --user` / D-Bus session environment `SHELL=/usr/bin/zsh`.
- **Why**: Transparent Kitty (`0.7`) without compositor blur made text hard to read on KDE Plasma Wayland (`kwin_wayland`), and the active Plasma session still carried `SHELL=/bin/bash` from before `chsh`, causing Kitty and Tmux to spawn Bash until explicitly configured.

