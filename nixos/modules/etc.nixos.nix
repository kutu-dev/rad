{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.rad.etc;

  containersStaticData = pkgs.stdenv.mkDerivation {
    name = "fileset";
    src = ../../containers;

    installPhase = ''
      mkdir -p $out
      cp -r $src/* $out
    '';
  };
in {
  options.rad.etc.enable = lib.mkEnableOption "Enable RAD NixOS /etc/rad directory module";

  config.environment.etc = lib.mkIf cfg.enable {
    "rad/c".source = lib.mkIf cfg.enable containersStaticData;
  };
}
