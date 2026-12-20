# Shared cross-distro package list for Nix (works on NixOS, Arch, Ubuntu, Fedora, etc.)
# Usage:
#   - Standalone / nix-env / nix profile: via default.nix or flake.nix
#   - Temporary test shell: nix-shell ~/dotfiles/nix/shell.nix
#   - NixOS configuration.nix: environment.systemPackages = import /path/to/dotfiles/nix/packages.nix pkgs;

pkgs:
let
  inherit (pkgs) lib;
  has = name: builtins.hasAttr name pkgs;
  opt = name: lib.optional (has name) pkgs.${name};

  # Handle nixpkgs font naming differences across channels (24.05 vs 24.11+ / unstable)
  nerdFontsList =
    if has "nerd-fonts" then
      (with pkgs.nerd-fonts; [
        jetbrains-mono
        fira-code
        symbols-only
      ])
    else
      opt "nerdfonts";

  notoEmoji =
    if has "noto-fonts-color-emoji" then
      [ pkgs.noto-fonts-color-emoji ]
    else
      opt "noto-fonts-emoji";

  notoCjk =
    if has "noto-fonts-cjk-sans" then
      [ pkgs.noto-fonts-cjk-sans ]
    else
      opt "noto-fonts-cjk";
in
(with pkgs; [
  # Core & Build Tools
  git
  stow
  curl
  wget
  unzip
  jq
  rsync
  gnumake
  cmake
  libtool
  libvterm
  inotify-tools

  # Shells, Terminal & Multiplexer
  zsh
  fish
  kitty
  tmux

  # Editors & Dev Tools
  neovim
  emacs
  tree-sitter
  gh
  ghq
  ripgrep
  fd
  fzf
  zoxide
  eza
  btop
  fastfetch
  htop
  tealdeer # tldr
  meld

  # i3wm & X11 / Desktop Utilities
  i3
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
  networkmanagerapplet
  pavucontrol
  (python3.withPackages (ps: [ ps.i3ipc ps.pygobject3 ]))
])
++ opt "xsecurelock"
++ opt "playerctl"
++ opt "flameshot"
++ opt "mpv"
++ opt "blueman"
++ opt "bluetui"
++ opt "boomer"
++ opt "vicinae"
++ opt "xset"
++ opt "gcc"
++ opt "unrar"
++ (if has "jdk25" then [ pkgs.jdk25 ] else opt "jdk21")
++ opt "firefox"
++ opt "floorp-bin"
++ opt "brave"
++ opt "vscode"
++ opt "zed-editor"
++ opt "localsend"
++ opt "noto-fonts"
++ opt "font-awesome"
++ nerdFontsList
++ notoEmoji
++ notoCjk

