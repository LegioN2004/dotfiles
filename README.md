# 🪟 Windows Dotfiles

This branch contains Windows-compatible dotfiles derived from the macOS branch.

## Herdr

The shared Herdr configuration is stored at:

```text
herdr/herdr/config.toml
```

Herdr reads its Windows configuration from:

```text
%APPDATA%\herdr\config.toml
```

Create the junction yourself with PowerShell:

```powershell
New-Item -ItemType Junction `
  -Path "$env:APPDATA\herdr" `
  -Target "C:\Users\milin\ghq\github.com\legion2004\dotfiles\herdr\herdr"
```

Back up and remove an existing Herdr configuration directory before creating the junction if it already exists.

## Included configurations

- Herdr
- Lazygit
- Neovim
- Emacs
- Vim

Ghostty, Btop, Tmux, Raycast, Yabai, SKHD, Fish, Zsh, macOS automation, Unix shell scripts, and macOS-specific package-manager configurations are not included on this branch.
