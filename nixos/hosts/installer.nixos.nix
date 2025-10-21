# This host profile module provides modifications required to run nixos-anywhere on an NixOS
# installer for a set of SSH keys stored at '//nixos/ssh/keys.ssh.pub'.
#
# Be aware that it's expected by the user to set the proper image variant
# when building the ISO as it cannot be easily defined with a NixOS module,
# e.g with `nixos-rebuild` and the `iso-installer` image variant:
#   `nixos-rebuild build-image --flake .#installer --image-variant iso-installer`
{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.rad.hosts.installer;
in {
  options.rad.hosts.installer.enable = lib.mkEnableOption "Enable RAD NixOS installer host module";

  config = lib.mkIf cfg.enable {
    rad.hosts.base.enable = true;
    rad.ssh.users = ["root"];

    environment.systemPackages = with pkgs; [
      # Used by nixos-anywhere as a more precise alternative to `hardware-configuration.nix`
      nixos-facter
    ];
  };
}
