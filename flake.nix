{
  description = "SonyHeadphonesClient (mos9527 fork, XM5/XM6 support), based on the nixpkgs package";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        sony-headphones-client = pkgs.callPackage ./package.nix { };
        default = sony-headphones-client;
      });

      # Same shape as the other local flakes: nixosModules.<system>.default.
      nixosModules = forAllSystems (pkgs: {
        default = import ./module.nix { package = self.packages.${pkgs.system}.default; };
      });

      overlays.default = final: _prev: {
        sony-headphones-client = final.callPackage ./package.nix { };
      };

      apps = forAllSystems (pkgs: rec {
        sony-headphones-client = {
          type = "app";
          program = pkgs.lib.getExe self.packages.${pkgs.system}.sony-headphones-client;
        };
        default = sony-headphones-client;
      });
    };
}
