{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.rad.hosts.server.base;
in {
  options.rad.hosts.server.base.enable = lib.mkEnableOption "Enable RAD NixOS server base host module";

  config = lib.mkIf cfg.enable {
    rad = {
      hosts.base.enable = true;

      audit.enable = true;
      packages.enable = true;
      users.enable = true;
      docker.enable = true;
      secrets.enable = true;

      proc.enable = true;
      etc.enable = true;

      boot = {
        enable = true;
        primaryDiskPath = "/dev/sda";
      };
    };

    facter.reportPath = ./hardware + "/${config.networking.hostName}.facter.json";
  };
}
