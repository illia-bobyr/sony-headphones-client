# NixOS module: `programs.sony-headphones-client.enable = true;`
{ package }:
{ config, lib, ... }:
let
  cfg = config.programs.sony-headphones-client;
in
{
  options.programs.sony-headphones-client = {
    enable = lib.mkEnableOption "SonyHeadphonesClient, a desktop client for Sony headphones";
    package = lib.mkOption {
      type = lib.types.package;
      default = package;
      defaultText = lib.literalExpression "sony-headphones-client.packages.\${system}.default";
      description = "The SonyHeadphonesClient package to install.";
    };
  };

  config = lib.mkIf cfg.enable {
    # The client talks to the headphones through BlueZ.
    hardware.bluetooth.enable = true;
    environment.systemPackages = [ cfg.package ];
  };
}
