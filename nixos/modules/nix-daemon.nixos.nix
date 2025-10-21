{
  lib,
  config,
  ...
}: let
  cfg = config.rad.nixDaemon;
in {
  options.rad.nixDaemon = {
    enable = lib.mkEnableOption "Enable RAD NixOS Nix daemon module";
  };

  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        # TODO: This a hack to allow rebuilding the system remotly with `nixos-rebuild`,
        #       see the issue at <https://github.com/NixOS/nixpkgs/issues/417006>.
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
