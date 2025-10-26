# Kernel parameters mostly borrowed and adapted for NixOS from K4YT3X `sysctl`
# repository README.
#
# See also the original source at <https://github.com/k4yt3x/sysctl/tree/master>.
#
# Licensed under the GNU General Public License Version 3 (GNU GPL v3),
#   available at: https://www.gnu.org/licenses/gpl-3.0.txt
# (C) 2020-2025 K4YT3X
# (C) 2025 Kutu
{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._kernelParameters;
in {
  options.rad.boot._kernelParameters.enable = lib.mkEnableOption "Enable the Rad NixOS custom kernel parameters module (private module!)";

  config = lib.mkIf cfg.enable {
    boot.kernelParams = let
      memory = [
        # Avoid merging similar sized kernel memory slab
        "slab_nomerge"

        # Zero any page given by the kernel
        "init_on_alloc=1"
        "init_on_free=1"

        # Enable page poisoning and page ownership tracking
        "page_poison=1"
        "page_owner=1"

        # Enable SLUB sanity checks, red zoning, and poisoning
        "slub_debug=FZP"

        # Randomize kernel free list
        "page_alloc.shuffle=1"
      ];

      mitigations = [
        # Mitigates the Spectre vulnerability,
        # see: <https://en.wikipedia.org/wiki/Spectre_(security_vulnerability)>
        "spectre_v2=on"
        "spec_store_bypass_disable=on"

        # Disable FineIBT since it is weaker than pure KCFI due to Spectre
        "cfi=kcfi"

        # Mitigates the Meltdown vulnerability,
        # see: <https://en.wikipedia.org/wiki/Kernel_page-table_isolation>
        "pti=on"

        # Mitigates all known CPU vulnerabilities
        "mitigations=auto"
      ];

      virtualisation = [
        # Enable IOMMU for Intel and AMD systems
        "intel_iommu=on"
        "amd_iommu=on"

        # Force IOMMU TLB invalidation
        "iommu.passthrough=0"
        "iommu.strict=1"
      ];

      syscalls = [
        # Disable the legacy virtual system calls optimization,
        # see: <https://stackoverflow.com/questions/19938324/what-are-vdso-and-vsyscall>
        "vsyscall=none"

        # Disable the 32-bit vDSO
        "vdso32=0"
      ];

      miscellaneous = [
        # Disable the interactive file system debugger for the ext2, ext3 and ext4
        # filesystems
        "debugfs=off"

        # Only allow loading kernel modules with a valid signature
        "module.sig_enforce=1"

        # Perform usercopy bounds checking
        "hardened_usercopy=1"

        # Force exposed pointers to be hashed
        "hash_pointers=always"

        # Randomize kernel stack offset on syscall entry
        "randomize_kstack_offset=on"

        # Make the kernel panic if the hardware reports an uncorrectable error
        "mce=0"
      ];
    in
      memory
      ++ mitigations
      ++ virtualisation
      ++ syscalls
      ++ miscellaneous;
  };
}
