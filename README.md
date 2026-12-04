# 🐧 Linux Dotfiles

Modular, high-performance dotfiles tailored for Arch / EndeavourOS Linux systems, managed with [GNU Stow](https://www.gnu.org/software/stow/). Designed to run **i3wm (X11)** cleanly alongside **KDE Plasma (Wayland)** without breaking Plasma theming or defaults.

> 🔗 **Other Branches**:
> - 🍎 **[macOS Branch](https://github.com/LegioN2004/dotfiles/tree/macos)** — Ghostty, pure Zsh & Fish (8ms), Doom Emacs, Raycast sleep/wake automation, Apple Silicon setup.
> - 🏠 **[Main Branch](https://github.com/LegioN2004/dotfiles/tree/main)** — Legacy root branch.

---

## ⚡ What's Included

| Component | Description |
| :--- | :--- |
| **Window Manager (X11)** | [i3wm](https://i3wm.org/) (`i3/`) with bundled `alternating_layouts.py`, native `i3bar` + zero-dependency Python JSON status (`i3bar-status.py`, Catppuccin Mocha pills), KDE Klipper-compatible clipboard picker (`Super+v`), Spectacle (`Print`), [Picom](https://github.com/yshui/picom) (`picom/`), [Rofi](https://github.com/davatorium/rofi) (`rofi/`), [Dunst](https://dunst-project.org/) (`dunst/`), and `feh` wallpaper rotation (`watch`). *(Hyprland & Waybar configs have been removed.)* |
| **Terminal** | [Kitty](https://sw.kovidgoyal.net/kitty/) — Fast, GPU-rendered terminal (`kitty/.config/kitty/kitty.conf`), also wired as i3's default terminal and `ttrm` tmux scratchpad. |
| **Shells** | • **Fish**: Sub-10ms startup, native `abbr` abbreviations for Pacman/Paru, systemd power shortcuts (`sus`, `pow`, `reb`), Git, and guarded optional tools.<br>• **Zsh**: Zero-framework DIY setup with daily cached `compinit`, `reloadzsh` (`SIGUSR1` live reload across shells/tmux), fast NVM/pnpm resolution, guarded `zoxide`/`pure` prompt, and standalone Git aliases. |
| **Editors & Multiplexer** | • **Doom Emacs** (`doom/`): Synced from `macos` branch — Corfu + Orderless, Vertico, Evil everywhere, zero-padding `vterm`, Tree-sitter, and `lsp-java` with Linux/macOS JDK detection.<br>• **Neovim** (`nvim/`): Synced from `macos` branch — `lazy.nvim`, LSP/Mason, custom devicons tabline (`tabline.lua`), persistent bottom terminal (`<space>/`), Harpoon2 (`<leader>1..4`), Snacks explorer (`<leader>-`), and Oil (`-`).<br>• **Tmux** (`tmux/`): TPM + `tmux-resurrect` + `tmux-sessionizer`. |
| **CLI Tools** | [Btop](https://github.com/aristocratos/btop), [Eza](https://github.com/eza-community/eza), [Zoxide](https://github.com/ajeetdsouza/zoxide), [Fzf](https://github.com/junegunn/fzf), [Ripgrep](https://github.com/BurntSushi/ripgrep), [Fd](https://github.com/sharkdp/fd). |

---

## 📸 Screenshot

### i3wm Rice
![i3wm Screenshot](./assets/images/archrice3rd.png)

---

## 🚀 Setup on Arch / EndeavourOS Linux

### 1. Packages

**Option A — Arch / EndeavourOS (`pacman` + `yay`)**

Run the unified cross-distro bootstrap script [`crossInstall.sh`](./crossInstall.sh) (uses `pacman` + `yay` on Arch/EndeavourOS, or Nix on other distros / with `--nix`), or install manually:

```bash
# Core base tools
sudo pacman -S --needed git stow base-devel

# i3wm X11 stack
sudo pacman -S --needed i3-wm i3lock xss-lock polybar picom dunst rofi feh maim xdotool xclip brightnessctl network-manager-applet

# Shells, Terminal, Editors & CLI Utilities
sudo pacman -S --needed fish zsh kitty neovim emacs tmux zoxide eza fzf ripgrep fd tree-sitter-cli ttf-jetbrains-mono-nerd
```

**Option B — Any Linux Distro / NixOS (`nix/`)**

Use [`nix/.config/nix/setup-nix.sh`](./nix/.config/nix/setup-nix.sh) and [`nix/.config/nix/packages.nix`](./nix/.config/nix/packages.nix) for a distro-agnostic Nix environment (see [`nix/README.md`](./nix/README.md) for `nix-shell`, `nix profile`, `stow nix`, and NixOS `configuration.nix` usage).

### 2. Clone the Repository

Clone the `linux` branch directly to `~/dotfiles`:

```bash
git clone -b linux git@github.com:LegioN2004/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 3. Symlink Configurations with GNU Stow

Use `stow` to symlink desired components into your home directory:

```bash
# 1. Shells & Terminal
stow zsh
stow fish
stow kitty

# 2. Editors, Multiplexer & Nix
stow nvim
stow doom
stow tmux
stow nix

# 3. i3wm (X11) Desktop Stack
stow i3 polybar picom rofi dunst
```

### 4. Doom Emacs Bootstrap

If `~/.config/emacs` is not cloned yet:

```bash
git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
~/.config/emacs/bin/doom sync
```

> [!NOTE]
> **KDE Plasma Coexistence**: This setup intentionally avoids overriding KDE Plasma configs (`~/.config/kde*`, `plasma*`, `kwin*`, `gtk-3.0`, `gtk-4.0`, `xsettingsd`, `~/.gtkrc-2.0`), so you can switch freely between **Plasma** and **i3** at your display manager login screen.

---

## ⌨️ Useful Linux Shell Shortcuts (`abbr` / `alias`)

Both Fish and Zsh come preconfigured with lightweight, zero-latency shortcuts:

| Category | Shortcut | Expands To |
| :--- | :--- | :--- |
| **Pacman / Paru** | `sps <pkg>`<br>`spsy`<br>`pr <pkg>`<br>`clean` | `sudo pacman -S <pkg>`<br>`sudo pacman -Sy <pkg>`<br>`paru -R <pkg>`<br>`sudo pacman -Rns (pacman -Qtdq)` |
| **System Power** | `sus`<br>`pow`<br>`reb`<br>`hib` | `systemctl suspend`<br>`poweroff`<br>`reboot`<br>`sudo systemctl hibernate` |
| **Configs** | `i3config`<br>`polybarconfig`<br>`picomconfig`<br>`kittyconfig`<br>`doomconfig`<br>`nvimconfig` | Directly opens corresponding config in `$EDITOR` |
| **Live Reload** | `sourcez` / `reloadzsh`<br>`sourcef` | Reloads Zsh (including active shells/tmux via `SIGUSR1`) or Fish config |
| **Git** | `gs` / `gst`<br>`gco`<br>`ga`<br>`gc` / `gcmsg` | `git status`<br>`git checkout`<br>`git add`<br>`git commit -m` |

---

## 📋 Change History & Rationale

👉 **See [docs/SYSTEM_CHANGES.md](docs/SYSTEM_CHANGES.md)** for a chronological log of all changes in this `dotfiles` repository (including the ML4W Hyprland cleanup, i3wm restoration, Doom Emacs & Neovim macOS sync, Fish/Zsh Linux adaptations, and KDE Plasma preservation) and why each change was made.

---

## 🛠️ Maintenance & Tips

- **Edit Dotfiles**: Edit files directly in `~/dotfiles/`. Since they are symlinked with Stow, changes are immediately active.
- **Push Updates**:
  ```bash
  cd ~/dotfiles
  git add .
  git commit -m "update: tweak configuration"
  git push origin linux
  ```
