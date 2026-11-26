{
  description = "SonyHeadphonesClient (mos9527 fork, XM5/XM6 support), based on the nixpkgs package";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      # `f` gets both the system string and the matching package set, so nobody
      # has to ask `pkgs` for its own system again.
      forAllSystems =
        f: nixpkgs.lib.genAttrs supportedSystems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        _system: pkgs: rec {
          sony-headphones-client = pkgs.callPackage ./package.nix { };
          default = sony-headphones-client;
        }
      );

      # NixOS modules are not per-system: they are evaluated against whatever
      # `pkgs` the consuming configuration has.
      nixosModules.default = ./module.nix;

      overlays.default = final: _prev: {
        sony-headphones-client = final.callPackage ./package.nix { };
      };

      apps = forAllSystems (
        system: pkgs: rec {
          sony-headphones-client = {
            type = "app";
            program = pkgs.lib.getExe self.packages.${system}.sony-headphones-client;
          };
          default = sony-headphones-client;
        }
      );
    };
}
