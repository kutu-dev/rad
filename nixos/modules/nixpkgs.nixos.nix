{
  lib,
  config,
  ...
}: let
  cfg = config.rad.nixpkgs;
in {
  options.rad.nixpkgs.enable = lib.mkEnableOption "Enable RAD nixpkgs settings NixOS module";

  config = lib.mkIf cfg.enable {
    nixpkgs = {
      hostPlatform = "x86_64-linux";

      config = {
        allowUnfree = true;
      };
    };
  };
}
