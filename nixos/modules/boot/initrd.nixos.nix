{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._initrd;
in {
  options.rad.boot._initrd.enable = lib.mkEnableOption "Enable the filesystem initrd (private module!)";

  config = lib.mkIf cfg.enable {
    boot.initrd = {
      enable = true;
      supportedFilesystems = ["btrfs"];

      postResumeCommands = lib.mkAfter ''
        mkdir -p /mnt
        mount -o subvol=/ /dev/disk/by-label/root-btrfs /mnt

        btrfs subvolume delete --recursive /mnt/@
        btrfs subvolume create /mnt/@

        umount /mnt
      '';
    };
  };
}
