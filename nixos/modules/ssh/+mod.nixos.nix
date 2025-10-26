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

      # HACK: The init stage 2 tries to read the host private keys and fail
      #       as the persistence binding are only available after user
      #       creation happens.
      #
      #       See also <https://github.com/nix-community/impermanence/issues/192>.
      hostKeys = [
        {
          type = "ed25519";
          path = "/persist/etc/ssh/ssh_host_ed25519_key";
        }
        {
          type = "rsa";
          bits = 4096;
          path = "/persist/etc/ssh/ssh_host_rsa_key";
        }
      ];

      extraConfig = builtins.readFile ./sshd.config;
    };

    users.users = lib.genAttrs cfg.users (_user: {
      openssh.authorizedKeys.keyFiles = [
        ../../../secrets/keys.ssh.pub
      ];
    });
  };
}
