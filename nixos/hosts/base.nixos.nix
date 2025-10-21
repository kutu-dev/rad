{
  lib,
  config,
  ...
}: let
  cfg = config.rad.hosts.base;
in {
  options.rad.hosts.base.enable = lib.mkEnableOption "Enable RAD NixOS common host module";

  config = lib.mkIf cfg.enable {
    rad = {
      nixpkgs.enable = true;
      nixDaemon.enable = true;

      ssh.enable = true;

      sudo.enable = true;
    };

    # Ports (including SSH) are opened automatically when needed by NixOS.
    networking.firewall.enable = true;

    time.timeZone = "Etc/UTC";
    system.stateVersion = "25.05";
  };
}
