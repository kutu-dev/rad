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
      supportedFilesystems = ["btrfs"];

      postResumeCommands = lib.mkAfter ''
        mkdir -p /mnt
        mount -o subvol=/ /dev/disk/by-label/primary-btrfs /mnt

        # NOTE: Deleting a btrfs subvolume is instantaneous,
        #       see `btrfs-subvolume(8)` man page:
        #         <https://www.man7.org/linux/man-pages/man8/btrfs-subvolume.8.html>

        btrfs subvolume delete --recursive /mnt/@
        btrfs subvolume create /mnt/@

        umount /mnt
      '';
    };
  };
}
