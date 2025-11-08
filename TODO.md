# TODO
- Improve toolchain
  - https://github.com/aksiksi/compose2nix/pull/80
  - Split in multiple files to avoid name collisions `rad-*` project name
  - Avoid recreating the ISO if the VM is already set
  - `foo.sh`

- Report `compose2nix` networks merge bug
- Custom icon for RAD

- VPN
  - <https://xeiaso.net/blog/my-wireguard-setup-2021-02-06/>
  - Limit SSH (port 22) to only inside the VPN
  - Open ports 80 and 443

- SOPS
  - In LOKS file encryption passphrase & USB (virtual for VM)
- Containers:
  - Ntfy.sh
- Bridge SystemD timers and ntfy.sh with drop-in files:
  <https://wiki.archlinux.org/title/Systemd#Drop-in_files>
- Local cache
- Backups with Matthew
- Migrate to `run0`? check:
  <https://discourse.nixos.org/t/run0-not-working-right/62772/5>


`audit.nix` and the Xe Iaso blog post paranoid nixos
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
- `net.ipv4` and `net.ipv6` K4YT3X's recommended configurations have not been
  used and left the NixOS defaults as my TCP/IP stack knowledge is not big enough
  to properly understand and dispatch them
- `nftables` based NixOS firewall (`networking.nftables.enable`) is not being in use
  because it has issues with Docker, see <https://github.com/docker/for-linux/issues/1472>.
- A local custom domain `rad.home.arpa` pointing to `127.0.0.1` is required for local development

## Acknowledgements
- <https://xeiaso.net/blog/paranoid-nixos-2021-07-18/>

- <https://github.com/k4yt3x/sysctl>
- <https://github.com/k4yt3x/sshd_config>

- Send email to https://k4yt3x.com/

## Checks
- Run `lscpu` and check threads per core