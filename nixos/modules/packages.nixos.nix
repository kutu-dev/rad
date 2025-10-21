{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.rad.packages;
in {
  options.rad.packages.enable = lib.mkEnableOption "Enable RAD packages NixOS module";

  config = lib.mkIf cfg.enable {
    environment.defaultPackages = lib.mkForce [];

    environment.systemPackages = with pkgs; [
      gitMinimal
    ];
  };
}
