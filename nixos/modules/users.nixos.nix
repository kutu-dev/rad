{
  lib,
  config,
  ...
}: let
  cfg = config.rad.users;
in {
  options.rad.users.enable = lib.mkEnableOption "Enable RAD users NixOS module";

  config = lib.mkIf cfg.enable {
    users.users.main = {
      enable = true;
      isNormalUser = true;

      # TODO(IMPROVE): Change this with Nix SOPS
      password = "110107";

      group = "main";
      extraGroups = ["wheel"];
    };

    users.groups.main = {};
    rad.ssh.users = ["main"];
  };
}
