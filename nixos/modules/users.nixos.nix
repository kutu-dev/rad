{
  lib,
  config,
  ...
}: let
  cfg = config.rad.users;
in {
  options.rad.users.enable = lib.mkEnableOption "Enable RAD users NixOS module";

  config = lib.mkIf cfg.enable {
    # Putting a exclamation mark (`!`) as the hash of the user password makes
    # impossible to log into it

    users.users.main = {
      enable = true;
      isNormalUser = true;

      hashedPasswordFile = config.sops.secrets.main-user-hashed-password.path;

      group = "main";
      extraGroups = ["wheel"];
    };

    rad.ssh.users = ["main"];
    users.groups.main = {};

    users.users.runner = {
      enable = true;
      isNormalUser = true;
      uid = 2000;

      hashedPassword = "!";

      group = "runner";
    };

    users.groups.runner.gid = 2000;

    users.users.root.hashedPassword = "!";
  };
}
