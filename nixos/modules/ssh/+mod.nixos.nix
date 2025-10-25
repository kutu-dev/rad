{
  lib,
  config,
  ...
}: let
  cfg = config.rad.ssh;
in {
  options.rad.ssh = {
    enable = lib.mkEnableOption "Enable RAD NixOS SSH module";

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      example = ["root" "alice" "bob"];
      description = "Users that should be allowed to start SSH connections";
    };
  };

  config = lib.mkIf cfg.enable {
    services.openssh = {
      enable = true;
      settings = {
        AllowUsers = cfg.users;

        PermitRootLogin =
          if (builtins.elem "root" cfg.users)
          then "prohibit-password"
          else "no";
      };

      extraConfig = builtins.readFile ./sshd.config;
    };

    users.users = lib.genAttrs cfg.users (_user: {
      openssh.authorizedKeys.keyFiles = [
        ../../../secrets/keys.ssh.pub
      ];
    });
  };
}
