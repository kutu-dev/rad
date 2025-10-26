{
  lib,
  config,
  ...
}: let
  cfg = config.rad.nixDaemon;
in {
  options.rad.nixDaemon.enable = lib.mkEnableOption "Enable RAD NixOS Nix daemon module";

  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        allowed-users = ["@wheel"];
        trusted-users = ["@wheel"];

        experimental-features = ["nix-command" "flakes" "pipe-operators"];
      };

      optimise = {
        automatic = true;
        dates = ["04:00"];
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };
    };
  };
}
