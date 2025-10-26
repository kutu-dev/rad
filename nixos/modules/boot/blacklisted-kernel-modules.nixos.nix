{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._blacklistedKernelModules;
in {
  options.rad.boot._blacklistedKernelModules.enable = lib.mkEnableOption "Enable the Rad NixOS blacklisted kernel modules module (private module!)";

  config = lib.mkIf cfg.enable {
    boot.blacklistedKernelModules = [
      "dccp"
      "sctp"
      "rds"
      "tipc"
      "n-hdlc"
      "ax25"
      "netrom"
      "x25"
      "rose"
      "decnet"
      "econet"
      "af_802154"
      "ipx"
      "appletalk"
      "psnap"
      "p8023"
      "p8022"
      "can"
      "atm"
      "cramfs"
      "freevxfs"
      "jffs2"
      "hfs"
      "hfsplus"
      "udf"
      "vivid"
      "thunderbolt"
      "firewire-core"
    ];
  };
}
