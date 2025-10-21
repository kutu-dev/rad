{
  lib,
  config,
  ...
}: let
  cfg = config.rad.sudo;
in {
  options.rad.sudo.enable = lib.mkEnableOption "Enable RAD sudo NixOS module";

  config = lib.mkIf cfg.enable {
        security.sudo.enable = false;

    security.sudo-rs = {
      enable = true;
      execWheelOnly = true;
    };
  };
}
