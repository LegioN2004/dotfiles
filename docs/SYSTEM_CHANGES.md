# 📋 Dotfiles Change History & Rationale (`linux` branch)

This document records, in chronological order, the changes made to this `dotfiles` directory on the `linux` branch, their exact Git commit hashes, and the reasoning behind each change.

> [!IMPORTANT]
> **Maintenance Rule for Future Updates**: Whenever new changes are committed to this repository, append an entry (or update the corresponding section) with the **exact Git commit hash(es)** (`git log -n 5 --oneline`) and the rationale so every change remains directly traceable via `git show <hash>`.

---

## 📑 Chronological Timeline

1. **Aug–Sep 2022 (`bf680de`..`01e676c`) — Foundation & GNU Stow Structure**
2. **Jan–Jul 2023 (`aa0b150`..`1324e58`) — i3wm X11 Rice, Hyprland Experiments & `crossInstall.sh`**
3. **Aug–Dec 2023 (`375fae5`..`fd66ad1`) — Neovim LSP/Lazy Setup & Shell Refinements**
4. **2024–2025 (`55e0b0c`..`9a86ad3`) — Input Method (`fcitx5`), Power (`tlp`), and Repo Cleanup**
5. **Mar–Aug 2026 (`77ce431`..`b2c356c`) — Tailscale, Tmux Sessionizer/Resurrect, Btop & Neovim Refactor**
6. **Nov 8, 2026 *(external to repo)* — ML4W Hyprland Installation Side Effects**
7. **Nov 11–14, 2026 (`2985db7`..`55d5a1a`) — Initial macOS-to-Linux Shell Sync & Alacritty Removal**
8. **Dec 4, 2026 (`8df3654`..`1c14707`) — ML4W/Hyprland Removal, i3wm Restoration, Doom Emacs & Neovim Sync, Shell Guarding, Kitty/Tmux Fixes & KDE Preservation**

---

## 1. Aug–Sep 2022 — Foundation & GNU Stow Structure
- **Commits**: `bf680de` (Initial commit), `f11bd87`..`af00887` (tmux, z jumper, `.stow-local-ignore`), `96cd45f`..`1dd968d` (README, vimrc, zsh, `.gitignore`), `c6fb478`..`01e676c` (neovide, tlp, ranger)
- **What changed**: Initial repository setup with GNU Stow package layout, `.stow-local-ignore`, `.gitignore`, base Vim/Tmux/Zsh configurations, TLP, Ranger, and helper scripts.
- **Why**: To manage dotfiles modularly across machines via symlinks without manual file copying.

---

## 2. Jan–Jul 2023 — i3wm X11 Rice, Hyprland Experiments & `crossInstall.sh`
- **Commits**: `aa0b150`..`36bff02` (i3status, vim tabline, polybar, herbstluftwm), `9aa09f7`..`fc1a833` (i3bar bumblebee-status, `feh` wallpaper cycler), `5e3546f` / `a200ee4` (Hyprland & fish configs), `cd86ae1` (Packer -> Lazy.nvim), `8e4646f` (Eric Murphy battery/polybar scripts), `8acfe44` / `f053af8` (Neorg & nvim-orgmode), `49fa35b` / `0952843` (`alternating_layouts.py` & i3 config), `d4a52b8`..`1324e58` (fail2ban, `crossInstall.sh`, minimalist install updates)
- **What changed**: Added full X11 window manager stack (`i3/`, `polybar/`, `picom/`, `rofi/`, `dunst/`, `sxhkd/`, `herbstluftwm/`, `watch`), experimented with `hyprland/` + `waybar/`, migrated Neovim from Packer to `lazy.nvim`, and added `crossInstall.sh` + `scripts-laptop/`.
- **Why**: Built a complete keyboard-driven tiling workflow for Arch Linux laptops while testing Wayland (`Hyprland`) alongside X11 (`i3wm`).

---

## 3. Aug–Dec 2023 — Neovim LSP/Lazy Setup & Shell Refinements
- **Commits**: `375fae5` (`switchMonitor.sh` & emacs updates), `14f17ac` (`.zshenv` SDKs), `1cb59f7`..`0d63a79` (LunarVim IDE experiments), `4b808ec` / `b8bfcc5` / `53038e6` (Neovim LSP/Mason setup), `f900217` (nvim, polybar, emacs), `dacc8f1` (Fish vi-mode & FZF), `fd66ad1` (nvim plugins)
- **What changed**: Configured Neovim LSP/Mason setup, Emacs/Polybar tweaks, and Fish shell FZF + vi-mode bindings.
- **Why**: Replaced VS Code/IDE workflows with a self-contained Neovim and Emacs editing environment.

---

## 4. 2024–2025 — Input Method, Laptop Power & Cleanup
- **Commits**: `263e8ba` / `0a5f3bb` (removed conflicting files, updated `.gitignore`), `350b63e` (fish fixes), `5a6f773` (`fcitx5/`), `bf29be0` (`tlp` config), `20a015d` (README update), `9a86ad3`
- **What changed**: Removed conflicting/unnecessary tracked files, updated `.gitignore`, added `fcitx5/`, updated `tlp` laptop power configuration, and updated documentation.
- **Why**: Improved laptop battery behavior, multilingual input support, and repository hygiene.

---

## 5. Mar–Aug 2026 — Tailscale, Tmux Sessionizer/Resurrect, Btop & Neovim Refactor
- **Commits**: `77ce431` / `b231d71` (`tailscale/`), `d3b21df`..`ce985ea` (`.tmux-cht-*`, `.gitignore`, `.tmux.conf`, `.tmux.powerline.conf`), `8d81cd2` (`btop/`), `2fbba51` / `991b100` (iTerm2 & Stats.plist), `d82bf6c`..`b385a40` (Neovim `keymaps.lua`, `auto-save.lua`, `auto-session.lua`, `telescope.lua`, `lspconfig.lua`), `88f6a16`..`b2c356c` (zsh updates, treesitter core updates, `tailwind-tools.lua`)
- **What changed**: Added `tailscale/`, updated `tmux/` with `tmux-sessionizer`, `tmux-cht-*`, powerline settings, and `tmux-resurrect`/`continuum`, added `btop/` config, and refactored Neovim core/plugins.
- **Why**: Standardized project-switching workflows across tmux sessions and modernized Neovim plugin APIs.

---

## 6. Nov 8, 2026 — ML4W Hyprland Installation Side Effects *(external to repo)*
- **Commits**: *(None — installed externally via `com.ml4w.dotfiles.stable`)*
- **What happened**: Installed `com.ml4w.dotfiles.stable` (`mylinuxforwork/dotfiles`) on EndeavourOS alongside an existing KDE Plasma desktop.
- **Impact**:
  - Created `~/.mydotfiles/` and replaced `~/.bashrc`, `~/.zshrc`, `~/.Xresources`, `~/.gtkrc-2.0`, and `~/.config/{fish,kitty,gtk-3.0,gtk-4.0,xsettingsd,btop,rofi,hypr,waybar,...}` with ML4W symlinks/configs (overwriting KDE Plasma's `Catppuccin-Mocha-Standard-Lavender-Dark` GTK theme with `Adwaita`).
  - Installed extra packages (`hyprland`, `waybar`, `swaync`, `quickshell`, `matugen`, `awww`, `nwg-look`, `nwg-displays`, `qt6ct`, `grim`, `slurp`, `cliphist`, `uwsm`, `nautilus`, `loupe`, `gnome-text-editor`, `vlc`, `gum`, `figlet`, `blueman`, `udiskie`, etc.), custom binaries in `~/.local/bin/`, `/usr/share/fonts/{FiraCode,Fira_Sans,Material-Icons}`, and icon themes (`Bibata-*`, `kora*`).

---

## 7. Nov 11–14, 2026 — Initial macOS-to-Linux Shell Sync (`2985db7`..`55d5a1a`)
- **Commits**: `2985db7`, `d6fe5c8`, `170e118`, `5fcf1bd`, `faa8f6b`, `a5b7977`, `55d5a1a`
- **What changed**:
  - `2985db7`: Removed macOS-only files (`iTerm2` plist, `Stats.plist`) and synced initial Zsh/Fish/Neovim updates.
  - `d6fe5c8` / `170e118` / `5fcf1bd`: Synced Option A Zsh (`compinit` cache + `.zsh_git_aliases`) and 8ms Fish (`abbr`) configs from `macos`.
  - `faa8f6b`: Removed `alacritty/` and `wezterm/`, tailored Fish/Zsh for Kitty & Arch Linux.
  - `a5b7977`: Streamlined Linux README with Stow setup, screenshots, and shortcuts.
  - `55d5a1a`: Fixed `pnpm` and `nvm` Node.js PATH resolution in both Fish and Zsh.
- **Why**: Brought macOS shell startup performance improvements to Linux while dropping legacy terminal configs.

---

## 8. Dec 4, 2026 — ML4W Removal, i3wm Restoration, Doom Emacs & Neovim Sync, Shell Guarding, Kitty/Tmux Fixes & KDE Preservation (`8df3654`..`1c14707`)

### 8.1 Removed ML4W User-Space Clutter & Preserved KDE Plasma (`8df3654`)
- **What changed**:
  - Restored pre-ML4W backups from `~/.mydotfiles/backups/com.ml4w.dotfiles.stable/20261108_205858/` to `~/.bashrc`, `~/.gtkrc-2.0`, `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.config/xsettingsd`, and `~/.config/btop`.
  - Deleted `~/.mydotfiles/`, ML4W symlinks in `~` and `~/.config/`, ML4W binaries in `~/.local/bin/` (`elephant`, `ml4w-*`, `oh-my-posh`, `pywalfox`, `walker`), ML4W app data in `~/.local/share/`, and ML4W-installed icon themes (`Bibata-Modern-*`, `kora`, `kora-pgrey`).
  - Stopped and masked `swaync.service`, `blueman-applet.service`, and `dunst.service` in `systemd --user`, added `~/.config/autostart/blueman.desktop` (`Hidden=true`), and restarted `plasma-plasmashell.service` so KDE Plasma's native `org.kde.plasma.Notifications` and `bluedevil` Bluetooth stack own notifications and Bluetooth by default (while `i3` still launches `dunst` explicitly in X11 i3 sessions).
- **Why**: Undid all ML4W overrides—including `swaync` hijacking `org.freedesktop.Notifications` and `blueman` auto-starting over `bluedevil`—without touching KDE Plasma (`~/.config/kde*`, `plasma*`, `kwin*`, `kcminputrc`, `dolphinrc`, `konsolerc`, `Qogir-Light` cursor, `breeze-dark` icons, `Catppuccin-Mocha-Standard-Lavender-Dark` GTK theme).

### 8.2 Removed Hyprland/Waybar & Restored `i3wm` X11 Stack (`8df3654`)
- **What changed**:
  - Deleted `hyprland/` and `waybar/` directories from `~/dotfiles`.
  - Updated `i3/.config/i3/config`:
    - Switched `$term` from removed `alacritty` to `kitty`, and updated `ttrm` scratchpad from `st` to `kitty --class ttrm -e tmux`.
    - Replaced missing `/home/sunny/...` and `~/Downloads/i3-alternating-layout/...` paths with `~/.config/i3/autotiling/alternating_layouts.py` and `~/dotfiles/assets/wallpapers/wall_editied.jpg` (and updated `watch` to rotate `~/dotfiles/assets/wallpapers/*`).
    - Replaced `light` with `brightnessctl` (already installed), replaced `thunar` with `dolphin` (already installed with Plasma), updated `maim` screenshot directory creation, fixed `$ws0` typo to `$ws10`, enabled `dunst` and `polybar/launch.sh`, and commented out the uninstalled `bumblebee-status` bar block.
  - Updated `polybar/.config/polybar/config.ini` (`card = amdgpu_bl1`, `adapter = AC`) and `polybar/.config/polybar/launch.sh` (`-c "$HOME/.config/polybar/config.ini"`).
  - Updated `picom/.config/picom/picom.conf.main` to remove legacy `jonaburg`-only flags/options (`--experimental-backends`, `transition-*`, `round-borders`, `refresh-rate`), fix a double-comma syntax error, and use upstream `blur-method = "dual_kawase"`.
- **Why**: Made the original `i3wm` configuration runnable out of the box on this EndeavourOS AMD laptop without installing redundant apps (`alacritty`, `thunar`, `light`, `bumblebee-status`).

### 8.3 Synced Doom Emacs (`doom/`) from `origin/macos` (`8df3654`)
- **What changed**:
  - Added `doom/.config/doom/{init.el,config.el,packages.el}` from `origin/macos` (Corfu + Orderless, Vertico, Evil, `vterm` zero-padding + `<leader> o h` bottom toggle, Tree-sitter, `lsp-java`).
  - Updated `doom/.config/doom/config.el` to guard macOS `s-c`/`s-v`/`s-x` bindings behind `(when (eq system-type 'darwin) ...)` and detect Linux JDKs (`/usr/lib/jvm/default`) alongside macOS Homebrew/Zulu JDKs.
  - Cloned `doomemacs` to `~/.config/emacs` and stowed `doom` to `~/.config/doom`.
- **Why**: Brought the active macOS Doom Emacs workflow to Linux while keeping the config cross-platform.

### 8.4 Synced Neovim (`nvim/`) from `origin/macos` (`8df3654`)
- **What changed**:
  - Synced `tabline.lua` (custom devicons tabline), `core/init.lua`, conflict-free `core/keymaps.lua`, `terminalpop.lua` (persistent bottom terminal on `<space>/`), `harpoon.lua` (`<leader>1..4`, `<leader>hp`, `<leader>hn`), `snacks.lua` (`<leader>-` tree explorer, `<leader>bd`), `oil.lua` (`<leader>_` float), `auto-save.lua`, `debugging.lua`, `linting.lua`, and `telescope.lua`; deleted `nvim-tree.lua`.
  - Stowed `nvim` to `~/.config/nvim` and bootstrapped plugins via `nvim --headless` (`lazy.nvim` cloned and built `LuaSnip`, `telescope-fzf-native.nvim`, etc.).
- **Why**: Unified Linux Neovim UX and keymaps with the `macos` branch.

### 8.5 Adapted Zsh & Fish from `origin/macos` for Linux (`8df3654`)
- **What changed**:
  - Updated `zsh/.zshrc`: added `typeset -gU path`, `reloadzsh()` + `TRAPUSR1` live reload, fixed `allFolders`/`folders`/`ff` subshell syntax (`$(...)`), replaced Hyprland/Nautilus aliases with `i3config`/`polybarconfig`/`picomconfig`/`kittyconfig`/`doomconfig` and `ex="dolphin &"`, and guarded optional tools (`fzf`, `zoxide`, `eza`, `prompt pure` with a two-line fallback `PROMPT` placing the directory above `❯`, Arch `zsh-autosuggestions`/`zsh-syntax-highlighting`).
  - Updated `fish/.config/fish/config.fish`: removed `hyprlconfig`/`waybarconf`/`grimblast`, added `doomconfig`, switched `ex` to `dolphin &`, and guarded `delta`/`trash`/`bat`/`lazygit`/`neovide`/`ranger` abbreviations so Fish works cleanly without installing unnecessary tools.
  - Symlinked `tmux-sessionizer` and `tmux-cht.sh` into `~/.local/bin/`.
- **Why**: Preserved macOS shell ergonomics and speed while preventing errors or broken builtins when optional CLI tools aren't installed.

### 8.6 Audited Arch Package Cleanup & Setup Script (`8df3654`)
- **What changed**: Added [`scripts-laptop/arch-cleanup-and-setup.sh`](../scripts-laptop/arch-cleanup-and-setup.sh) to remove the Nov 8 ML4W/Hyprland packages (`pacman -Rns`), remove `/usr/share/fonts/{FiraCode,Fira_Sans,Material-Icons}` copied by ML4W's `_fonts.sh`, and install minimal i3wm, Emacs, Fish, `zoxide`, `tree-sitter-cli`, and `ttf-jetbrains-mono-nerd` (`pacman -S --needed`), followed by `doom sync`.
- **Why**: `pacman` requires interactive `sudo` authentication; providing an audited script prevents accidental removal of KDE Plasma or shared tools (`kitty`, `rofi`, `xclip`, `brightnessctl`, `network-manager-applet`, `eza`, Nerd Fonts).

### 8.7 Kitty Wayland Blur, Font, Default Zsh Shell & Tmux Glyphs (`709aea3`, `a98ad85`, `907946e`, `7826ee9`, `1c14707`)
- **Commits**:
  - `709aea3`: Set `background_opacity 0.78` and `background_blur 32` in `kitty/.config/kitty/kitty.conf`.
  - `a98ad85`: Placed `font_family JetBrainsMono Nerd Font` cleanly at the top of `kitty/.config/kitty/kitty.conf` (and updated Antigravity IDE `~/.config/Antigravity IDE/User/settings.json` to `JetBrainsMono Nerd Font`).
  - `907946e`: Added `shell zsh` explicitly to `kitty/.config/kitty/kitty.conf` and updated `systemd --user` / D-Bus `SHELL=/usr/bin/zsh`.
  - `7826ee9`: Added `set -g default-shell /usr/bin/zsh` to `tmux/.tmux.conf`.
  - `1c14707`: Removed broken `symbol_map ... Symbols Nerd Font Mono` in `kitty/.config/kitty/kitty.conf` (which matched `NotoSansMono-Regular.ttf` in fontconfig and turned Nerd Font / tmux Powerline glyphs into `_`) and guarded TPM path (`~/.tmux/plugins/tpm/tpm`) in `tmux/.tmux.conf`.
- **Why**: Transparent Kitty (`0.7`) without compositor blur made text hard to read on KDE Plasma Wayland (`kwin_wayland`), the active Plasma session still carried `SHELL=/bin/bash` from before `chsh`, and the mismatched `symbol_map` broke `eza` and `tmux` Powerline glyphs.

### 8.8 Tmux UTF-8 Locale Fix (`391dee7`)
- **Commit**: `391dee7`
- **What changed**:
  - Added `env LANG=en_IN.UTF-8` and `env LC_CTYPE=en_IN.UTF-8` to `kitty/.config/kitty/kitty.conf`.
  - Updated `zsh/.zshenv` and `fish/.config/fish/config.fish` to normalize `LANG`/`LC_CTYPE` with `.UTF-8` when `LANG` lacks a UTF-8 suffix, and aliased `tmux` to `tmux -u`.
  - Updated live `systemd --user` / D-Bus session environment (`LANG=en_IN.UTF-8`, `LC_CTYPE=en_IN.UTF-8`).
- **Why**: System `/etc/locale.conf` sets `LANG=en_IN` (without `.UTF-8`), causing `tmux` clients to omit the `UTF-8` flag (`#{client_flags}` lacked `UTF-8`) and replace every multi-byte Nerd Font icon and Powerline glyph (``, ``, ``) with `_`. Adding `.UTF-8` restores `UTF-8` client mode in `tmux` across all sessions.

### 8.9 Browser Cleanup & Floorp Migration (`e997d79`)
- **Commit**: `e997d79`
- **What changed**:
  - Deleted Waterfox, Zen Browser, and leftover ML4W user-space profiles/caches (~2.8 GB across `~/.waterfox`, `~/Waterfox`, `~/.config/zen`, `~/.cache/{waterfox,zen,yay/waterfox-bin,yay/zen-browser*,awww,cliphist,elephant,ml4w,oh-my-posh,pip,pipx,quickshell,wal}`).
  - Updated `i3/.config/i3/config` (`$mod2+g` -> `floorp`) and `scripts-laptop/arch-cleanup-and-setup.sh` to remove `waterfox-bin` and `zen-browser-bin`, install `floorp-bin` via `yay`, and prune pacman/yay caches (`pacman -Sc`, `yay -Sc`).
- **Why**: Replaced unused Waterfox and Zen Browser installations and reclaimed ~2.8 GB of stale browser and ML4W caches.

### 8.10 Full Arch Bootstrap Script & Cross-Distro Nix Setup (`29da88c`)
- **Commit**: `29da88c`
- **What changed**:
  - Rewrote [`scripts-laptop/arch-cleanup-and-setup.sh`](../scripts-laptop/arch-cleanup-and-setup.sh) from a one-time ML4W removal script into a full, idempotent Arch Linux bootstrap script covering all currently used base, shell, editor, dev, i3wm X11, font, repo, and AUR (`yay` + `floorp-bin`, `brave-bin`, `visual-studio-code-bin`, `antigravity-ide`, `localsend-bin`, `freedownloadmanager`) packages, plus Stow, Doom Emacs, and Zsh setup.
  - Added [`nix/`](../nix/README.md) (`packages.nix`, `shell.nix`, `default.nix`, `flake.nix`, `setup-nix.sh`) providing a distro-independent Nix package bundle (`nix profile` / `nix-env`), temporary `nix-shell`, and NixOS `configuration.nix` reuse, plus Nix profile `PATH` guards in `zsh/.zprofile` and `fish/.config/fish/config.fish`.
- **Why**: Allows reproducing the exact same environment cleanly on a fresh Arch Linux install or across any Linux distribution (including NixOS) without distro-specific package-manager differences.

### 8.11 Full GNU Stow Refactor for `nix/` and `tmux/` Helpers (`f9dd524`)
- **Commit**: `f9dd524`
- **What changed**:
  - Restructured `nix/` into a GNU Stow package (`nix/.config/nix/{nix.conf,packages.nix,shell.nix,default.nix,flake.nix,setup-nix.sh}` + `nix/.config/nixpkgs/config.nix`) and stowed it into `~/.config/nix` and `~/.config/nixpkgs`.
  - Moved `tmux-sessionizer` and `tmux-cht.sh` into `tmux/.local/bin/` and re-stowed `tmux` so `stow tmux` manages `~/.local/bin/tmux-*` alongside `~/.tmux*`, removing manual `ln -sf` calls from `scripts-laptop/arch-cleanup-and-setup.sh` and `nix/.config/nix/setup-nix.sh`.
- **Why**: Keeps all dotfiles and user scripts managed consistently through GNU Stow (`stow zsh fish kitty nvim doom i3 polybar picom rofi dunst tmux nix`).

### 8.12 Consolidated Bootstrap into `crossInstall.sh` (`3c14e5d`)
- **Commit**: `3c14e5d`
- **What changed**:
  - Rewrote root [`crossInstall.sh`](../crossInstall.sh) with the full Arch (`pacman` + `yay`) bootstrap, Stow linking, Doom Emacs setup, and Zsh setup, plus `--nix` / automatic non-Arch fallback to [`nix/.config/nix/setup-nix.sh`](../nix/.config/nix/setup-nix.sh).
  - Removed the temporary `scripts-laptop/arch-cleanup-and-setup.sh` script and updated [`README.md`](../README.md).
- **Why**: `crossInstall.sh` at the repo root is the canonical cross-distro entry point rather than maintaining a duplicate setup script in `scripts-laptop/`.

### 8.13 Shared KWallet6 Auto-Unlock Across KDE Plasma & i3wm (`85e5550`)
- **Commit**: `85e5550`
- **What changed**:
  - Verified `kwallet-pam` (`6.8.3-1`), `/usr/lib/pam_kwallet_init`, `/usr/bin/socat`, and SDDM's `/etc/pam.d/sddm` (`pam_kwallet5.so` auth + session `auto_start`).
  - Backed up `~/.config/i3/config` to `~/.local/state/i3-config.bak-20261204` and added `exec --no-startup-id /usr/lib/pam_kwallet_init` before browser startup in `i3/.config/i3/config`.
  - Created Stow-managed `brave/.config/brave-flags.conf` and `brave/.config/brave-origin-flags.conf` with `--password-store=kwallet6` (stowed into `~/.config/`), and added `kwallet-pam` + `brave` Stow package to `crossInstall.sh` and `setup-nix.sh`.
- **Why**: Without `/usr/lib/pam_kwallet_init` and `--password-store=kwallet6`, Chromium/Brave falls back to a different encryption backend in i3wm than KDE Plasma, invalidating Google session cookies when switching between sessions.

### 8.14 Native `i3bar` + `i3status-rust` Status Bar (`a1dd167`)
- **Commit**: `a1dd167`
- **What changed**:
  - Added Stow-managed `i3/.config/i3status-rust/config.toml` with a Catppuccin Mocha theme (`plain` + color overrides), FontAwesome/Nerd Font icons, Wi-Fi/wired network (`net`), CPU, memory, thermal sensor, `amdgpu_bl1` backlight (`brightnessctl` scroll), PipeWire sound (`pavucontrol` right-click), `BAT0` battery, and date/time.
  - Switched `i3/.config/i3/config` from `polybar/launch.sh` to native `i3bar` (`status_command i3status-rs ~/.config/i3status-rust/config.toml`) with matching Catppuccin Mocha workspace colors.
  - Added `i3status-rust` to `crossInstall.sh`, `nix/.config/nix/packages.nix`, and `README.md`.
- **Why**: Lightweight, zero-IPC native `i3bar` setup that reloads cleanly with i3 (`$mod+Shift+r`) and matches the Catppuccin Mocha look.

### 8.15 Catppuccin Mocha Floating Pill Islands in Native `i3bar` (`550220c`)
- **Commit**: `550220c`
- **What changed**:
  - Enabled `i3bar_command i3bar --transparency`, `#00000000` transparent bar background, `padding 4px 8px`, and Catppuccin Mocha Mauve/Surface workspace pills in `i3/.config/i3/config`.
  - Updated `i3/.config/i3status-rust/config.toml` to wrap each module as a `#1e1e2e` floating rounded pill (`start_separator = "\ue0b6"`, `separator = "\ue0b4 \ue0b6"`, `end_separator = "\ue0b4"`, `separator_bg = "#00000000"`, `separator_fg = "#1e1e2e"`).
- **Why**: Brings the Option 1 Catppuccin Mocha floating pill island look natively to `i3bar` without Polybar.

### 8.16 Picom v13 Config Deprecation Cleanup (`1626fa1`)
- **Commit**: `1626fa1`
- **What changed**: Commented out `glx-no-stencil = true` and changed `"_GTK_FRAME_EXTENTS@:c"` to `"_GTK_FRAME_EXTENTS@"` in `picom/.config/picom/picom.conf.main`.
- **Why**: `picom 13-2` deprecated `glx-no-stencil` and the `:c` target type specifier, causing startup warnings/errors in i3.

### 8.17 Automatic Workspace 3 Routing for Antigravity & IDEs (`8649376`)
- **Commit**: `8649376`
- **What changed**: Updated `i3/.config/i3/config` `assign` rules to route Antigravity IDE (`antigravity-ide`), VS Code (`com.microsoft.VSCode` / `Code`), Zed (`dev.zed.Zed`), Cursor, Windsurf, JetBrains suite (`jetbrains-*`, `idea`), and Sublime Text automatically to `$ws3`, moved browsers (`Brave`, `Firefox`, `Floorp`, `Chrome`) to `$ws2`, and added `dolphin` to `$ws4`.
- **Why**: Keeps all IDEs pinned to Workspace 3 automatically, matching the macOS `yabai` workspace layout.

### 8.18 i3 Screenshots, `$mod+space` Rofi & Rofi Workspace Apps Launcher (`c813bbe`)
- **Commit**: `c813bbe`
- **What changed**:
  - Added `i3/.config/i3/scripts/screenshot.sh` (`maim` + `xclip` clipboard copy + `notify-send` + `~/Pictures/Screenshots/`) and wired `Print`, `$mod+Print`, `Shift+Print`, and `Ctrl+*Print` with `--release` in `i3/.config/i3/config`.
  - Changed Rofi launcher binding to `$mod+space` (moving `focus mode_toggle` to `$mod+Shift+t` to avoid conflict).
  - Removed automatic browser startup (`exec --no-startup-id brave`) from `i3/.config/i3/config` and added Stow-managed `i3/.config/i3/scripts/start-workspace.sh` + `i3/.local/share/applications/workspace-apps.desktop` (**Start Workspace Apps** in Rofi) to launch `kitty`, `brave-origin`, and `emacs` on demand.
- **Why**: Prevents X11 keygrab races on `Print`, matches `$mod+space` launcher muscle memory, and avoids auto-opening a browser until triggered from Rofi.

### 8.19 Spectacle Screenshot UI, Zero-Dependency `i3bar` Pill Status & KDE Klipper Clipboard in i3 (`602ef3b`)
- **Commit**: `602ef3b`
- **What changed**:
  - Replaced `maim` auto-screenshot script (`screenshot.sh` removed) with `bindsym --release Print exec --no-startup-id spectacle -l` so Spectacle's interactive UI opens without auto-saving screenshots.
  - Replaced `i3status-rs` (uninstalled) with zero-dependency `i3/.config/i3/scripts/i3bar-status.py` (Python 3 stdlib JSON protocol emitting Catppuccin Mocha floating pill islands with click/scroll controls for `nmcli`, `brightnessctl`, `pactl`/`pavucontrol`), and removed `i3status-rust` from `crossInstall.sh` / `nix/.config/nix/packages.nix` / `i3/.config/i3status-rust/`.
  - Added `i3/.config/i3/scripts/clipboard.py` (background X11 watcher + Rofi picker reading KDE Klipper's `~/.local/share/klipper/history3.sqlite` alongside i3 copies) bound to `$mod2+v` (`Super+v`, matching KDE's `Meta+V`).
- **Why**: Fixes `status_command not found` immediately without needing extra packages, stops unwanted automatic screenshot files, and brings KDE's clipboard history workflow to i3wm.

### 8.20 Fix `i3bar` Pill Cap Alignment & Tighten Spacing (`82ab571`)
- **Commit**: `82ab571`
- **What changed**: Replaced ``/`` glyph caps in `i3/.config/i3/scripts/i3bar-status.py` with uniform-height `#1e1e2e` Catppuccin Mocha badges (`border: #313244`, 1px border, `separator_block_width: 3`) and tightened `i3bar` padding to `3px 6px` (`tray_padding 3`).
- **Why**: In `i3bar` with vertical padding, font-height `\ue0b6`/`\ue0b4` glyphs rendered shorter than the padded block background, creating protruding side tabs and overly wide gaps. Uniform bordered blocks align cleanly with workspace buttons and keep spacing tight.

### 8.21 Fix `tmux` Session Saving (`tmux-resurrect`, `tmux-continuum`, TPM) (`1b5d30f`)
- **Commit**: `1b5d30f`
- **What changed**: Fixed `@ressurect-strategy-nvim` typo to `@resurrect-strategy-nvim 'session'` in `tmux/.tmux.conf`, replaced macOS-only `@continuum-boot 'on'` / `@continuum-boot-options 'iterm'` with `@continuum-restore 'on'`, set `run '~/.tmux/plugins/tpm/tpm'`, installed TPM (`~/.tmux/plugins/tpm`) + plugins (`tmux-resurrect`, `tmux-continuum`, `tmux-sensible`) with `~/.config/tmux/plugins -> ~/.tmux/plugins`, and added TPM/plugin installation to `crossInstall.sh` and `nix/.config/nix/setup-nix.sh`.
- **Why**: Session saving was broken on Linux because TPM and `tmux-resurrect`/`tmux-continuum` were never installed, and `@ressurect-strategy-nvim` had a typo alongside macOS `iterm` boot options.

### 8.22 Fix Doom Emacs Modules Submodule & Rofi GUI Launch (`e648b53`)
- **Commit**: `e648b53`
- **What changed**: Initialized the missing `sources/doom+` git submodule (`https://github.com/doomemacs/modules`) in `~/.config/emacs`, ran `doom sync --force` and `doom sync --env` (building all 168 module packages and generating `05-doom-env.load.el` for GUI launches outside interactive shells), and updated `crossInstall.sh` and `nix/.config/nix/setup-nix.sh` to clone Doom Emacs with `--recursive`, initialize `sources/doom+/modules` when missing, and run `doom sync --env`.
- **Why**: Doom Emacs v3 keeps core modules under the `sources/doom+` submodule, which was empty after a non-recursive shallow clone. Launching `emacs` from Rofi failed on `Unable to find theme file for 'doom-one'` with `&nopath` across all 44 modules.

### 8.23 Harden i3wm Polkit Agent & Screen Locking (`3cd74bb`)
- **Commit**: `3cd74bb`
- **What changed**: Enabled `/usr/lib/polkit-kde-authentication-agent-1` autostart in `i3/.config/i3/config`, replaced undefined `$i3lockwall` and bare `i3lock` in `$mode_system` (`l`, `s`, `h`) with `loginctl lock-session` (triggering `xss-lock`), and added `exec_always --no-startup-id sh -c 'xset s 300 5 && xset dpms 300 300 300'` for 5-minute idle blanking/auto-lock.
- **Why**: Ensures GUI privilege prompts use a Polkit agent, fixes suspend/hibernate locking in `$mode_system`, and enables idle screen locking via `xss-lock` + DPMS.

### 8.24 Remove i3 Window Top Bars & Configure Antigravity `kwallet6` Keyring (`2723913`)
- **Commit**: `2723913`
- **What changed**: Switched `workspace_layout tabbed` to `workspace_layout default` and added `hide_edge_borders smart` in `i3/.config/i3/config`; created `~/.config/antigravity-ide-flags.conf` with `--password-store=kwallet6`.
- **Why**: `workspace_layout tabbed` forced i3 to draw a top tab/title bar on every workspace, and `/usr/bin/antigravity-ide` needed `--password-store=kwallet6` to use the unlocked KWallet6 keyring instead of prompting for weaker encryption.

### 8.25 Fix i3 Clipboard Watcher (Text + Images), KDE Dark Mode, & Stow Antigravity Flags (`3b43a0a`)
- **Commit**: `3b43a0a`
- **What changed**: Upgraded `i3/.config/i3/scripts/clipboard.py` to track both text and `image/png` clipboard items in `~/.local/state/i3-clipboard/` (with Rofi image thumbnail previews and PID-file replacement), switched `i3/.config/i3/config` to `exec_always` for `clipboard.py watch`, added `i3/.xprofile` (`QT_QPA_PLATFORMTHEME=kde`) and `dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME=kde` in `i3/config`, and moved `antigravity-ide-flags.conf` into `brave/.config/` and stowed `i3` and `brave`.
- **Why**: `clipboard.py watch` wasn't running on reload and only tracked text; `QT_QPA_PLATFORMTHEME` was unset in i3wm causing KDE/Qt apps to fall back to light mode despite `kdeglobals` using `CatppuccinMochaSaphhire` / `breezedark`.

### 8.26 Capture Live Clipboard Immediately on `Super+v` Open (`f76a0b5`)
- **Commit**: `f76a0b5`
- **What changed**: Refactored `i3/.config/i3/scripts/clipboard.py` with shared `capture_current_clipboard()` and `prepend_entry()` helpers so `show_menu()` captures the active clipboard item immediately when invoked, in addition to the background `watch_loop()`, and restarted `i3` (`i3-msg restart`) so `exec_always` launched the watcher directly under `i3`.
- **Why**: `i3-msg reload` does not launch `exec_always` daemons (`i3-msg restart` is required), and capturing on menu open guarantees the current clipboard text or PNG image always appears at the top of Rofi.

### 8.27 Add Clipboard Delete/Clear Shortcuts & Enforce KDE Dark Mode (`f6cb15f`)
- **Commit**: `f6cb15f`
- **What changed**: Added `Del` (delete selected entry, tracking deleted/ignored keys in `ignored.json` and clearing matching live X11 clipboard content) and `Shift+Del` (clear clipboard history) keybinds plus a `-mesg` hint bar in `i3/.config/i3/scripts/clipboard.py` (remapped `kb-remove-char-forward` to `Control+d` to avoid `Delete` conflict); added `i3/.config/environment.d/90-kde-dark.conf` (`QT_QPA_PLATFORMTHEME=kde`) and passed `env QT_QPA_PLATFORMTHEME=kde` to Rofi, Dolphin, and Spectacle bindings in `i3/.config/i3/config`.
- **Why**: Lets you remove or wipe clipboard items directly from `Super+v` Rofi, and ensures KDE/Qt6 apps launched in the live i3 session (whose root `i3` process started before `.xprofile` existed) inherit `QT_QPA_PLATFORMTHEME=kde` and load `KDEPlasmaPlatformTheme6.so` + `kdeglobals` dark colors immediately.

### 8.28 Switch Launcher & Clipboard to Vicinae (Keep Rofi on Side) (`cec61d8`)
- **Commit**: `cec61d8`
- **What changed**: Replaced `clipboard.py watch` startup in `i3/.config/i3/config` with `vicinae server` (with `QT_QPA_PLATFORMTHEME=kde`), rebound `$mod+space` (`Alt+Space`) to `vicinae toggle`, rebound `$mod2+v` (`Super+v`) to `vicinae cmd launch clipboard:history`, kept `$mod+d` (`Alt+d`) bound to Rofi, stopped the background `clipboard.py watch` daemon, and restarted `i3`.
- **Why**: Uses Vicinae's native launcher and clipboard history UI while keeping Rofi configured and accessible on `$mod+d`.

### 8.29 Fix Immediate `tmux` Exit Caused by Empty `tmux-resurrect` Snapshot
- **What changed**: Removed the empty 8-byte `~/.local/share/tmux/resurrect/tmux_resurrect_20261205T001729.txt` (`state__`-only) snapshot and repointed `~/.local/share/tmux/resurrect/last` to `tmux_resurrect_20261205T001539.txt`.
- **Why**: With `@continuum-restore 'on'`, `tmux` auto-restored the empty `last` snapshot on startup (0 sessions/windows) and exited immediately upon opening in Kitty.

### 8.30 Fix `i3lock` White Screen & Suspend Race (`6b19030`)
- **Commit**: `6b19030`
- **What changed**: Updated `xss-lock` in `i3/.config/i3/config` to use `i3lock -c 1e1e2e -i "$HOME/dotfiles/assets/wallpapers/landscapes (5).png" -F -e --nofork`, pointed `$mod+shift+x` to `loginctl lock-session`, and changed `$mode_system` `s`/`h` to call `systemctl suspend` / `systemctl hibernate` directly (letting `xss-lock` handle pre-sleep locking).
- **Why**: `i3lock` only supports PNG images, so `.jpg` failed silently and fell back to a plain white screen; calling `loginctl lock-session && systemctl suspend` together raced with `xss-lock --transfer-sleep-lock`.

### 8.31 Switch Locker to `xsecurelock` & Screenshots to `flameshot` (`9eb19c5`)
- **Commit**: `9eb19c5`
- **What changed**: Switched `xss-lock` in `i3/.config/i3/config` from `i3lock` to `xsecurelock`, rebound `Print` to `flameshot gui`, and added `Shift+Print` for quick full-screen screenshots (`flameshot full -c -p ~/Pictures/Screenshots`), keeping `spectacle` installed.
- **Why**: Replaces `i3lock` with a reliable dark prompt locker (`xsecurelock`), fixes media keys via `playerctl`, and provides fast interactive/full screenshots via `flameshot`.

### 8.32 Fix `xss-lock` `exec_always`, `xsecurelock` Asterisks, Media Keys, & `Sys_Req` (`ee289a6`)
- **Commit**: `ee289a6`
- **What changed**: Changed `xss-lock` in `i3/.config/i3/config` to `exec_always` (killing any stale `xss-lock` before starting with `XSECURELOCK_PAM_SERVICE=system-auth`, `XSECURELOCK_PASSWORD_PROMPT=asterisks`, `XSECURELOCK_SHOW_DATETIME=1`, and Catppuccin dark colors), expanded `playerctl` bindings with `--no-startup-id` plus `XF86AudioForward`/`XF86AudioRewind`/`XF86AudioStop`, and added `Sys_Req`, `Shift+Sys_Req`, and `$mod2+Print` alongside `Shift+Print` for full Flameshot screenshots (`env QT_QPA_PLATFORMTHEME=kde`).
- **Why**: `exec` didn't restart `xss-lock` on `i3-msg restart` (leaving sleep/lock disabled), `Shift+Print` translates to `Sys_Req` on X11, and some keyboards emit `XF86AudioForward`/`Rewind` for media navigation.

### 8.33 Custom `ktm2` Blurred-Center Lockscreen for Manual & Suspend Locks (`3c22a93`)
- **Commit**: `3c22a93`
- **What changed**: Generated `assets/wallpapers/ktm2_lock.png` (`1366x768`) from `assets/wallpapers/ktm2.png` using ImageMagick with a sharp full-screen background and a frosted/blurred dark center panel (`560x250`, rounded border), added `i3/.config/i3/scripts/lock-saver.sh` rendering it inside `xsecurelock` via `mpv --wid="${XSCREENSAVER_WINDOW}"`, and updated `xss-lock` in `i3/.config/i3/config` (`XSECURELOCK_SAVER=~/.config/i3/scripts/lock-saver.sh`, `JetBrainsMono Nerd Font:size=11`, Catppuccin prompt colors) for both manual (`Alt+Shift+x`) and suspend/sleep locks.
- **Why**: Displays `ktm2.png` clearly on the lockscreen with a blurred center lock panel so the prompt text stands out while keeping both manual and suspend locks unified through `xss-lock`.

### 8.34 Fix Wallpaper Scaling & Aspect Distortion (`64fb780`)
- **Commit**: `64fb780`
- **What changed**: Updated `watch` to switch `feh --bg-scale` to `feh --bg-fill`, filter only `.jpg`/`.jpeg`/`.png` files while excluding `*_lock.*` and subdirectories, and use `/tmp/dotfiles-watch.pid` for clean replacement; switched `i3/.config/i3/config` to `exec_always --no-startup-id ~/dotfiles/watch`.
- **Why**: `--bg-scale` stretched ultrawide wallpapers (`1365x586` like `ktm10`–`ktm12`) disproportionately to `1366x768`, and globbing `*` included subdirectories and the blurred lockscreen image. `--bg-fill` fills the screen cleanly while preserving original aspect ratio.

### 8.35 Remove Blurred Center Box from Lockscreen (`ca09c7c`)
- **Commit**: `ca09c7c`
- **What changed**: Removed `assets/wallpapers/ktm2_lock.png` and updated `i3/.config/i3/scripts/lock-saver.sh` to display `assets/wallpapers/ktm2.png` directly without the blurred center panel.
- **Why**: Uses the clean, unblurred `ktm2.png` image for both manual (`Alt+Shift+x`) and suspend lockscreens.

### 8.36 Configure Kiview Quick Preview for Dolphin (`823c0de`)
- **Commit**: `823c0de`
- **What changed**: Bound `Control+space` in `i3/.config/i3/config` to `env QT_QPA_PLATFORMTHEME=kde XDG_SESSION_TYPE=x11 kiview --shortcut` and added `for_window [class="(?i)kiview"] floating enable, resize set 960 640, move position center`.
- **Why**: Enables quick file preview in Dolphin with `Ctrl+Space` without intercepting global typing on bare `Space`, keeps Kiview in dark mode, and floats/centers the preview window over Dolphin.

### 8.37 Fix Kiview `The name is not activatable` via `org.kde.klipper` D-Bus Shim (`8cde120`)
- **Commit**: `8cde120`
- **What changed**: Added `i3/.config/i3/scripts/klipper-dbus-shim.py` implementing `org.kde.klipper.klipper` (`/klipper`, `getClipboardContents` / `setClipboardContents` / `clearClipboardContents` backed by `xclip`), autostarted via `exec_always` in `i3/.config/i3/config`, and added `--release` to the `Control+space` binding.
- **Why**: Kiview unconditionally queries `org.kde.klipper` over D-Bus on launch; outside Plasma `plasmashell` is not running, causing `The name is not activatable`. The shim satisfies that D-Bus contract cleanly in i3wm without conflicting with KDE Plasma or Vicinae.

### 8.38 Add Stowed `helium.desktop` & Assign Helium to Workspace 2 (`a52f631`)
- **Commit**: `a52f631`
- **What changed**: Created `i3/.local/share/applications/helium.desktop` pointing to `helium-wrapper %U` and `product_logo_256.png`, stowed `i3`, updated desktop database, and added `helium` to the Workspace 2 `assign` rule in `i3/.config/i3/config`.
- **Why**: Makes the tarball-extracted Helium browser show up properly with its icon and working window actions in both Rofi (`Alt+d`) and Vicinae (`Alt+Space`), and routes it to Workspace 2 automatically.

### 8.39 Add `sleep-down` & `wake up` Launcher Scripts (`8e4b9f9`)
- **Commit**: `8e4b9f9`
- **What changed**: Added `i3/.config/i3/scripts/sleep-down.sh` (powers off & rfkill-blocks Bluetooth, closes all i3 GUI windows except `kitty`/`ttrm`, then calls `systemctl suspend`), `i3/.config/i3/scripts/wake-up.sh` (opens Brave Origin, Helium wrapper, and dark-themed Dolphin without touching Bluetooth), and their stowed `.desktop` entries (`sleep-down.desktop`, `wake-up.desktop`).
- **Why**: Provides one-shot sleep/resume app workflows directly from Vicinae (and Rofi).

### 8.40 Switch i3 Default Layout Back to `tabbed` (`ecccf5e`)
- **Commit**: `ecccf5e`
- **What changed**: Changed `workspace_layout default` back to `workspace_layout tabbed` in `i3/.config/i3/config` and reloaded `i3`.
- **Why**: Opens all new workspaces in tabbed mode by default.

### 8.41 Assign PdfCraft & GridCraft to Workspace 5 (`788a17d`)
- **Commit**: `788a17d`
- **What changed**: Added `assign [class="(?i)(pdfcraft|gridcraft)"] $ws5` to `i3/.config/i3/config` and reloaded `i3`.
- **Why**: Routes `ai.storyteller.pdfcraft` and `ai.storyteller.gridcraft` (and case-insensitive variants) directly to Workspace 5.

### 8.42 Keep Lockscreen Visible 5m & Auto-Suspend After 10m (`5e2ecb6`)
- **Commit**: `5e2ecb6`
- **What changed**: Added `XSECURELOCK_BLANK_TIMEOUT=300` and `XSECURELOCK_BLANK_DPMS_STATE=off` to `xss-lock` in `i3/.config/i3/config`; added a wake-safe 600s suspend loop (60 × `sleep 10` ticks with cleanup `trap` on unlock) inside `i3/.config/i3/scripts/lock-saver.sh`, and restarted `i3`.
- **Why**: Prevents `xsecurelock`'s default 5-second blank timeout from turning the screen black immediately after waking from suspend, keeping it visible for 5 minutes and suspending again after 10 minutes without unlock.

### 8.43 Autostart `blueman-applet` in i3 System Tray (`27868c6`)
- **Commit**: `27868c6`
- **What changed**: Added `exec_always --no-startup-id sh -c 'pgrep -x blueman-applet >/dev/null || exec blueman-applet'` to `i3/.config/i3/config` and restarted `i3`.
- **Why**: Launches the Bluetooth tray applet automatically in `i3bar` alongside `nm-applet`.

### 8.44 Enable Left-Click Actions in `dunst` Notifications (`52614f6`)
- **Commit**: `52614f6`
- **What changed**: Updated `dunst/.config/dunst/dunstrc` to set `mouse_left_click = do_action, close_current`, `mouse_middle_click = close_current`, and `browser = /usr/bin/xdg-open`, then reloaded `dunst`.
- **Why**: Left-clicking a notification previously only dismissed it (`close_current`) instead of invoking the app's action (e.g., jumping to the WhatsApp chat in Brave Origin).

### 8.45 Add Do Not Disturb (`DND`) Toggle (`5b8ab0b`)
- **Commit**: `5b8ab0b`
- **What changed**: Added `i3/.config/i3/scripts/toggle-dnd.sh` (toggles `dunstctl set-paused` with status notifications), stowed `i3/.local/share/applications/toggle-dnd.desktop` for Vicinae/Rofi, and bound `Super+d` (`$mod2+d`) in `i3/.config/i3/config`.
- **Why**: Provides one-keystroke / launcher-accessible Do Not Disturb mode for `dunst`.

### 8.46 Add Display Zoom, Crisp App Zoom, & Touchpad Pinch Config (`b3a5734`)
- **Commit**: `b3a5734`
- **What changed**: Added `i3/.config/i3/scripts/display-zoom.sh` (`xrandr --scale` between `0.5` and `1.0`), bound `Alt+Super+Scroll` / `Alt+Super+0` for live display zoom and `Super+Scroll` / `Super+0` for crisp app-level zoom (`xdotool key ctrl+plus/minus/0`), stowed `i3/.config/libinput-gestures.conf` for 2-finger pinch-to-zoom, and added conditional `libinput-gestures` autostart in `i3/.config/i3/config`.
- **Why**: Enables both global display scaling zoom and crisp native zoom via scroll wheel and touchpad pinch gestures.

### 8.47 Replace `xrandr` Zoom with `boomer` & Set `Super+Scroll` to Fast Scroll (`c9b5a52`)
- **Commit**: `c9b5a52`
- **What changed**: Removed `i3/.config/i3/scripts/display-zoom.sh` and reset `eDP-1` scale to `1x1`; rebound `Alt+Super+Scroll` (and `Alt+Super+z`) to launch `boomer`; rebound `Super+Scroll Up/Down` to fast scrolling (`xdotool click --clearmodifiers --repeat 8 --delay 1 4/5`).
- **Why**: `xrandr --scale` flickered heavily; `boomer` provides smooth, flicker-free zoom/pan/spotlight on X11, and `Super+Scroll` now scrolls 8× faster.

### 8.48 Sync Newly Installed Tools to Arch & Nix Package Lists (`f431fb1`)
- **Commit**: `f431fb1`
- **What changed**: Updated `crossInstall.sh` (official: `xsecurelock`, `xorg-xset`, `mpv`, `flameshot`, `playerctl`, `blueman`, `bluetui`, `python-gobject`; AUR: `brave-origin-bin`, `vicinae-bin`, `kiview`, `boomer-git`) and `nix/.config/nix/packages.nix` (`opt` entries for `xsecurelock`, `playerctl`, `flameshot`, `mpv`, `blueman`, `bluetui`, `boomer`, `vicinae`, `xset`, plus `ps.pygobject3`).
- **Why**: Keeps both Arch and cross-distro Nix bootstrap configs aligned with the current desktop setup.

### 8.49 Bind `Super+3` & `Super+4` to Flameshot (`b9dffdf`)
- **Commit**: `b9dffdf`
- **What changed**: Bound `$mod2+3` (`Super+3`) to `flameshot gui` (interactive area/sizing) and `$mod2+4` (`Super+4`) to `flameshot full -c -p ~/Pictures/Screenshots` (full screen, copied & saved) in `i3/.config/i3/config`, then reloaded `i3`.
- **Why**: Provides convenient Super-number shortcuts for interactive and full-screen screenshots alongside `Print` / `Shift+Print`.
