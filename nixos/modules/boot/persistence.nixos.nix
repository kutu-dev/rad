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
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
      ];

      files = [
        "/etc/machine-id"
        "/etc/key.age.priv"
      ];
    };
  };
}
