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

    # HACK: The persistence binding (e.g. `/etc`) are only available after user
    #       creation happens, making imposible to relay on them for `neededForUsers`
    #       secrets.
    sops.age.keyFile = "/persist/etc/key.age.priv";

    sops.secrets.mainUserHashedPassword.neededForUsers = true;
  };
}
