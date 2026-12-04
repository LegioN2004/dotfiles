# Declarative user environment bundle for classic Nix (`nix-env -i -f default.nix`)
{ pkgs ? import <nixpkgs> { config.allowUnfree = true; } }:

pkgs.buildEnv {
  name = "legion-dotfiles-env";
  paths = import ./packages.nix pkgs;
  pathsToLink = [ "/bin" "/share" "/lib" "/etc" ];
}

