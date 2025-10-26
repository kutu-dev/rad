# TODO
- Finish sysctl
- SOPS
  - In LOKS file encryption passphrase & USB (virtual for VM)
- VPN
  - <https://xeiaso.net/blog/my-wireguard-setup-2021-02-06/>
- Enable nftables
- Containers:
  - Ntfy.sh
- Bridge SystemD timers and ntfy.sh with drop-in files:
  <https://wiki.archlinux.org/title/Systemd#Drop-in_files>
- Local cache
- Backups with Matthew
- Harden `root`
- Migrate to `run0`?
  <https://discourse.nixos.org/t/run0-not-working-right/62772/5>

```nix
  services.syslogd.enable = true;
  services.syslogd.extraConfig = ''
    *.*  -/var/log/syslog
  '';
  services.journald.forwardToSyslog = true;
```

## Notes
- SSH only available with ed25519
- Not using a hardened kernel because it's more insecure,
  see <https://github.com/NixOS/nixpkgs/pull/133587>
- `security.lockKernelModules` is disable because it forces you to preload all
  modules that may be used, see <https://github.com/NixOS/nixpkgs/issues/29019>
- Still debating about including ClamAV or if it only makes sense for scanning things
  like email attachments
- Hyperthreading is enable to not kill performance

## Acknowledgements
- <https://xeiaso.net/blog/paranoid-nixos-2021-07-18/>

- <https://github.com/k4yt3x/sysctl>
- <https://github.com/k4yt3x/sshd_config>

- Send email to https://k4yt3x.com/

## Checks
- Run `lscpu` and check threads per core