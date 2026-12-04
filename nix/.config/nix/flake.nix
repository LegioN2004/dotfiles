{
  description = "LegioN2004 cross-distro Linux dotfiles package environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      mkPkgs = system: import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      packages = forAllSystems (system:
        let pkgs = mkPkgs system;
        in {
          default = pkgs.buildEnv {
            name = "legion-dotfiles-env";
            paths = import ./packages.nix pkgs;
            pathsToLink = [ "/bin" "/share" "/lib" "/etc" ];
          };
        });

      devShells = forAllSystems (system:
        let pkgs = mkPkgs system;
        in {
          default = import ./shell.nix { inherit pkgs; };
        });

      # Convenience export for NixOS configuration.nix / Home Manager
      nixosModules.packages = { pkgs, ... }: {
        nixpkgs.config.allowUnfree = true;
        environment.systemPackages = import ./packages.nix pkgs;
      };
    };
}

