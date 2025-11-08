{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.rad.hosts.server.base;
in {
  imports = [
    ../_containers/+mod.nixos.nix
  ];

  options.rad.hosts.server.base.enable = lib.mkEnableOption "Enable RAD NixOS server base host module";

  config = lib.mkIf cfg.enable {
    rad.hosts.base.enable = true;

    rad.packages.enable = true;
    rad.users.enable = true;
    rad.secrets.enable = true;
    rad.audit.enable = true;
    rad.proc.enable = true;
    rad.etc.enable = true;

    virtualisation.docker.package = pkgs.docker_25;

    rad.boot = {
      enable = true;
      primaryDiskPath = "/dev/sda";
    };

    facter.reportPath = ./hardware + "/${config.networking.hostName}.facter.json";
  };
}
