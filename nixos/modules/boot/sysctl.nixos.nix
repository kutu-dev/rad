# Runtime kernel parameters borrowed and adapted for NixOS from K4YT3X `sysctl`
# repository.
#
# See also the original source at <https://github.com/k4yt3x/sysctl/tree/master>.
#
# Licensed under the GNU General Public License Version 3 (GNU GPL v3),
#   available at: https://www.gnu.org/licenses/gpl-3.0.txt
# (C) 2020-2025      K4YT3X
# (C) 2020-2021 [^1] IceCodeNew
# (C)      2021 [^1] Samuel FORESTIER
# (C) 2021-2024 [^1] HorlogeSkynet
# (C)      2022 [^1] shenzhui007
# (C)      2025      Kutu
#
# [^1]: Aproximated contribution years from Git commit logs
#
# Warning from original source:
# > Multiple sources have been consulted while writing this configuration
# > file (e.g., nixCraft's sysctl.conf). Some sources may not have been cited.
# >
# > Please refer to Linux's kernel documentations or reach out to the author
# > should you have any questions or recommendations.
{
  lib,
  config,
  ...
}: let
  cfg = config.rad.boot._sysctl;

  kernel = {
    # enable ASLR
    # turn on protection and randomize stack, vdso page and mmap + randomize brk base address
    "kernel.randomize_va_space" = 2;

    # Disable kernel system request debugging
    "kernel.sysrq" = 0;

    # restrict access to kernel address space,
    # kernel pointers printed using %pK will be replaced with 0’s
    # regardless of privileges
    "kernel.kptr_restrict" = 2;

    # Disable ptraces for all users, it will break LXC v6+ procfs emulation
    # for unprivileged containers, see <https://github.com/lxc/lxcfs/issues/636>
    "kernel.yama.ptrace_scope" = 3;

    # Restrict kernel logs to root only
    "kernel.dmesg_restrict" = 1;

    # Restrict eBPF JIT compiler to root only
    "kernel.unprivileged_bpf_disabled" = 1;

    # Disables kexec as it can be used to livepatch the running kernel
    "kernel.kexec_load_disabled" = 1;

    # Panic after just one kernel warning/oops[^1].
    #
    # [^1]: "Serious but non-fatal" error,
    # see also <https://en.wikipedia.org/wiki/Linux_kernel_oops>
    "kernel.warn_limit" = 1;
    "kernel.oops_limit" = 1;

    # Restrict perf subsystem usage
    "kernel.perf_event_paranoid" = 3;
    "kernel.perf_cpu_time_max_percent" = 1;
    "kernel.perf_event_max_sample_rate" = 1;

    # Prevent unprivileged attackers from loading vulnerable line disciplines
    # with the TIOCSETD ioctl
    "dev.tty.ldisc_autoload" = 0;

    # Disable TIOCSTI which can be used to inject keypresses
    # breaks screen readers
    "dev.tty.legacy_tiocsti" = 0;

    # Allow more process IDs
    "kernel.pid_max" = 4194304;
  };

  virtualisation = {
    # Do not allow mmap in lower addresses
    "vm.mmap_min_addr" = 65536;

    # Improve mmap ASLR effectiveness
    "vm.mmap_rnd_bits" = 32;
    "vm.mmap_rnd_compat_bits" = 16;

    # Prevent unprivileged users from accessing userfaultfd restricts the syscall
    # to the privileged users or the CAP_SYS_PTRACE capability
    "vm.unprivileged_userfaultfd" = 0;
  };

  filesystem = {
    # Disallow core dumping by SUID/SGID programs
    "fs.suid_dumpable" = 0;

    # Protect the creation of hard links, one of the following conditions
    # must be fulfilled:
    #   - the user can only link to files that he or she owns
    #   - the user must first have read and write access to a file, that he/she wants to link to
    "fs.protected_hardlinks" = 1;

    # Protect the creation of symbolic links to avoid TOCTOU race conditions,
    # one of the following conditions must be fulfilled:
    #   - the process following the symbolic link is the owner of the symbolic link
    #   - the owner of the directory is also the owner of the symbolic link
    #
    # See also: <https://dfir.ch/posts/today_i_learned_protected_symlinks/>
    "fs.protected_symlinks" = 1;

    # Avoid opening files (normal or FIFOs) whose owner is not the owner of the process
    # in world writable sticky directories (e.g. `/tmp`).
    #
    # See also: <https://www.marcusfolkesson.se/blog/protected-fifos-and-regular-files/>
    "fs.protected_fifos" = 2;
    "fs.protected_regular" = 2;

    # Increase the amount of files that can be watched, each file watch
    # handle takes 1080 bytes, so up to 540 MiB of memory will be consumed
    # if all 524288 handles are used
    "fs.inotify.max_user_watches" = 524288;
  };

  networking = {
    # Increase the maximum length of processor input queues to avoid package drops
    "net.core.netdev_max_backlog" = 250000;

    # Enable BPF JIT hardening for all users
    "net.core.bpf_jit_harden" = 2;

    # Socket data receiving buffer default and max size
    "net.core.rmem_default" = 8388608;
    "net.core.rmem_max" = 536870912;

    # Socket data sending buffer default and max size
    "net.core.wmem_default" = 8388608;
    "net.core.wmem_max" = 536870912;

    # Socket user ancillary and control data max size,e.g. `iovec` I/O vectors
    "net.core.optmem_max" = 40960;
  };
in {
  options.rad.boot._sysctl.enable = lib.mkEnableOption "Enable the Rad NixOS sysctl module (private module!)";

  config = lib.mkIf cfg.enable {
    boot.kernel.sysctl = kernel // virtualisation // filesystem // networking;
  };
}
