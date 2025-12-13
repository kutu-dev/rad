{
  lib,
  config,
  ...
}: let
  cfg = config.rad.hosts.server.dev;
in {
  options.rad.hosts.server.dev.enable = lib.mkEnableOption "Enable RAD NixOS server dev host module";

  config = lib.mkIf cfg.enable {
    rad.hosts.server.base.enable = true;

    rad.containers = {
      traefik.enable = true;
      gatus.enable = true;
    };

    networking.hostName = "dev";

    facter.reportPath = ./hardware/dev.facter.json;
  };
}
