{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._bootloader;
in {
  options.rad.boot._bootloader.enable = lib.mkEnableOption "Enable RAD NixOS booloader module (private module!)";

  config = lib.mkIf cfg.enable {
    # NOTE: These mountpoints (`xbootldrMountPoint` & `efiSysMountPoint`) MUST
    #       match the partitions and mountpoints declared with Disko

    boot.loader = {
      systemd-boot = {
        enable = true;
        xbootldrMountPoint = "/boot";
      };

      efi = {
        efiSysMountPoint = "/efi";
        canTouchEfiVariables = true;
      };
    };
  };
}
