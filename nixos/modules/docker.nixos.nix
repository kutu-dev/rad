{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.rad.docker;
in {
  options.rad.docker.enable = lib.mkEnableOption "Enable RAD NixOS Docker module";

  config = lib.mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;

      package = pkgs.docker_25;
      autoPrune.enable = true;
    };

    virtualisation.oci-containers.backend = "docker";
  };
}
