{
  lib,
  options,
  config,
  ...
}: let
  cfg = config.rad.boot;
in {
  imports = [
    ./bootloader.nixos.nix
    ./disko.nixos.nix
    ./initrd.nixos.nix
    ./persistence.nixos.nix
    ./blacklisted-kernel-modules.nixos.nix
    ./kernel-parameters.nixos.nix
    ./sysctl.nixos.nix
  ];

  options.rad.boot = {
    enable = lib.mkEnableOption "Enable RAD NixOS booloader module";

    primaryDiskPath = lib.mkOption {
      type = lib.types.str;

      example = "/dev/sda";
      description = "Path to the primary drive on installation time";
    };
  };

  config = lib.mkIf cfg.enable {
    rad.boot = {
      _bootloader.enable = true;
      _initrd.enable = true;
      _persistence.enable = true;
      _blacklistedKernelModules.enable = true;
      _kernelParameters.enable = true;
      _sysctl.enable = true;

      _disko.enable = true;
      _disko.primaryDiskPath = cfg.primaryDiskPath;
    };
  };
}
