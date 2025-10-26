{
  lib,
  options,
  config,
  ...
}: let
  cfg = config.rad.proc;
in {
  options.rad.proc.enable = lib.mkEnableOption "Enable RAD NixOS proc filesystem module";

  config = lib.mkIf cfg.enable {
    fileSystems."/proc" = {
      fsType = "proc";
      device = "proc";

      options = ["nosuid" "nodev" "noexec" "hidepid=2"];

      neededForBoot = true;
    };
  };
}
