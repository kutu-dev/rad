{
  lib,
  options,
  ...
}: let
  cfg = options.rad.boot;
in {
  imports = [
    ./bootloader.nixos.nix
    ./disko.nixos.nix
    ./initrd.nixos.nix
    ./persistence.nixos.nix
  ];

  options.rad.boot = {
    enable = lib.mkEnableOption "Enable RAD NixOS booloader module (private module!)";

    primaryDiskPath = lib.mkOption {
      type = lib.types.str;

      example = "/dev/sda";
      description = "Path to the primary drive on installation time (private module!)";
    };
  };

  config = lib.mkIf (lib.traceValSeq cfg.enable) {
    # Let's only allow enabling all this modules together as they depend on
    # each other

    rad.boot._bootloader.enable = (lib.traceVal true);
    #rad.boot._initrd.enable = true;
    #rad.boot._persistence.enable = true;

    #rad.boot._disko.enable = true;
    #rad.boot._disko.primaryDiskPath = cfg.primaryDiskPath;
  };
}
