{
  lib,
  config,
  ...
}: let
  cfg = config.rad.secrets;
in {
  options.rad.secrets.enable = lib.mkEnableOption "Enable RAD secrets NixOS module";

  config = lib.mkIf cfg.enable {
    sops.defaultSopsFile = ../../secrets/data.enc.yaml;
    sops.age.keyFile = "/etc/key.age.priv";

    sops.secrets.mainUserHashedPassword.neededForUsers = true;
  };
}
