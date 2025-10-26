{
  config,
  lib,
  ...
}: let
  cfg = config.rad.audit;
in {
  options.rad.audit.enable = lib.mkEnableOption "Enable RAD NixOS Linux audit tracing module";

  config = lib.mkIf (cfg.enable) {
    security.auditd.enable = true;
    security.audit.enable = true;
    security.audit.rules = [
      "-a exit,always -F arch=b64 -S execve"
    ];
  };
}
