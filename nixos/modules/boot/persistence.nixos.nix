{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._persistence;
in {
  options.rad.boot._persistence.enable = lib.mkEnableOption "Enable the filesystem persistence (private module!)";

  config = lib.mkIf cfg.enable {
    fileSystems."/persist".neededForBoot = true;

    # Ensure that the earliest logs are also saved
    fileSystems."/var/log".neededForBoot = true;

    environment.persistence."/persist" = {
      hideMounts = true;

      directories = [
        "/home/runner/c"

        "/var/lib/nixos"
        "/var/lib/systemd/coredump"

        "/var/lib/docker"
      ];

      files = [
        "/etc/machine-id"
        "/etc/key.age.priv"

        # Not saving this will make SSH clients to panic as they will think
        # a MitM is happening
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"

        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_rsa_key.pub"
      ];
    };
  };
}
