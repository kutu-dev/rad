{
  lib,
  config,
  ...
}: let
  cfg = config.rad.systems;
in {
  options.rad.systems.enable = lib.mkEnableOption "Enable RAD systems flake-parts module";

  config.systems = lib.mkIf cfg.enable [
    "x86_64-linux"
    "aarch64-linux"

    "x86_64-darwin"
    "aarch64-darwin"
  ];
}
