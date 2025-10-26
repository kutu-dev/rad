# Kernel parameters borrowed and adapted for NixOS from K4YT3X `sysctl`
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
in {
  options.rad.boot._sysctl.enable = lib.mkEnableOption "Enable the Rad NixOS sysctl module (private module!)";

  config = lib.mkIf cfg.enable {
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

    # disable TIOCSTI which can be used to inject keypresses
    # breaks screen readers
    "dev.tty.legacy_tiocsti" = 0;

    # Allow more process IDs
    "kernel.pid_max" = 4194304;
  };
}
