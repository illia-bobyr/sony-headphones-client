# sony-headphones-client

A Nix flake packaging
[mos9527's SonyHeadphonesClient](https://github.com/mos9527/SonyHeadphonesClient),
which supports newer devices such as the WH-1000XM5 and WH-1000XM6. It is
adapted from the nixpkgs package; the header of [`package.nix`](package.nix)
explains how the two differ.

## Try it

```sh
nix run github:illia-bobyr/sony-headphones-client
```

## Install into a Nix profile

```sh
nix profile add github:illia-bobyr/sony-headphones-client
nix profile upgrade sony-headphones-client
nix profile remove sony-headphones-client
```

On older Nix versions, use `nix profile install` instead of `nix profile add`.
Bluetooth (BlueZ) has to be enabled on the host.

## Use it on NixOS

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sony-headphones-client = {
      url = "github:illia-bobyr/sony-headphones-client";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, sony-headphones-client, ... }: {
    nixosConfigurations.<host> = nixpkgs.lib.nixosSystem {
      modules = [
        sony-headphones-client.nixosModules.default
        { programs.sony-headphones-client.enable = true; }
        # ...
      ];
    };
  };
}
```

The module installs the client and enables `hardware.bluetooth`. To use only the
package instead, add `sony-headphones-client.overlays.default` to
`nixpkgs.overlays`, or reference
`sony-headphones-client.packages.<system>.default` directly.

## Updating

`package.nix` pins an upstream commit; its comments list what has to change
together when bumping it.

## License

MIT, see [LICENSE](LICENSE).
