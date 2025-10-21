{
  lib,
  config,
  ...
}: let
  cfg = config.rad.hosts.server.prod;
in {
  options.rad.hosts.server.prod.enable = lib.mkEnableOption "Enable RAD NixOS server prod host module";

  config = lib.mkIf cfg.enable {
    rad.hosts.server.base.enable = true;
    networking.hostName = "prod";
  };
}
