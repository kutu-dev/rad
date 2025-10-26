{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._disko;
in {
  options.rad.boot._disko = {
    enable = lib.mkEnableOption "Enable the filesystem Disko NixOS module (private module!)";

    primaryDiskPath = lib.mkOption {
      type = lib.types.str;

      example = "/dev/sda";
      description = "Path to the primary drive on installation time (private module!)";
    };
  };

  config = lib.mkIf cfg.enable (let
    esp = {
      name = "ESP";
      size = "500M";
      type = "EF00";

      content = {
        type = "filesystem";
        format = "vfat";
        mountpoint = "/efi";
        mountOptions = ["umask=0077" "noexec"];
      };
    };

    # Partition where the "Linux specific boot files"
    # (NixOS generations, Linux kernels, initrd, etc) are stored,
    # loaded by systemd-boot (which is installed at the ESP partition).
    #
    # Avoids filling up the EFI partition with junk data.
    xbootldr = {
      name = "XBOOTLDR";
      size = "2G";
      type = "EA00";

      content = {
        type = "filesystem";
        format = "vfat";
        mountpoint = "/boot";
        mountOptions = ["umask=0077" "noexec"];
      };
    };

    swap = {
      name = "SWAP";
      size = "24G";
      type = "8200";

      content = {
        type = "swap";
        randomEncryption = true;
      };
    };

    subvolumes = {
      "@" = {
        mountOptions = [
          "compress=zstd:3"
          "noatime"
          "noexec"
        ];

        mountpoint = "/";
      };

      "@nix" = {
        mountOptions = [
          "compress=zstd:3"
          "noatime"
        ];
        mountpoint = "/nix";
      };

      # Put system logs on a different partition to ensure high availability
      "@var-log" = {
        mountOptions = [
          "compress=zstd:3"
          "noatime"
          "noexec"
        ];
        mountpoint = "/var/log";
      };

      "@persist" = {
        mountOptions = [
          "compress=zstd:3"
          "noatime"
          "noexec"
        ];

        mountpoint = "/persist";
      };
    };
  in {
    disko.devices.disk.primary = {
      device = cfg.primaryDiskPath;
      type = "disk";

      content = {
        type = "gpt";

        partitions = {
          inherit esp;
          inherit xbootldr;
          inherit swap;

          root = {
            name = "PRIMARY";
            size = "100%";
            type = "8304";

            content = {
              name = "primary-luks";
              type = "luks";

              settings.allowDiscards = true;

              #passwordFile = "/tmp/secret.key";

              # Try to avoid system freezes
              extraOpenArgs = [
                "--perf-no_read_workqueue"
                "--perf-no_write_workqueue"
              ];

              content = {
                type = "btrfs";
                extraArgs = ["-L" "primary-btrfs" "-f"];

                inherit subvolumes;
              };
            };
          };
        };
      };
    };
  });
}
