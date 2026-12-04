# Temporary Nix shell with all packages from packages.nix (leaves host OS untouched).
# Run with: nix-shell ~/dotfiles/nix/shell.nix
{ pkgs ? import <nixpkgs> { config.allowUnfree = true; } }:

pkgs.mkShell {
  name = "legion-dotfiles-shell";
  packages = import ./packages.nix pkgs;

  shellHook = ''
    export LANG="''${LANG:-en_IN.UTF-8}"
    case "$LANG" in
      *UTF-8*|*utf8*) ;;
      *) export LANG="$LANG.UTF-8" ;;
    esac
    export LC_CTYPE="$LANG"
    echo "Loaded LegioN2004 Nix shell environment. Type 'exit' to leave."
  '';
}

