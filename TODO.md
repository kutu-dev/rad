# TODO
- SOPS
  - In user main password
  - In LOKS file encryption passphrase

- VPN
- Follow: <https://xeiaso.net/blog/paranoid-nixos-2021-07-18/>
- Follow: <https://saylesss88.github.io/nix/index.html>
- Follow: <https://github.com/k4yt3x/sysctl>
- Enable nftables


- Why not use `--use-remote-sudo` with the installer?
  - https://github.com/nix-community/nixos-anywhere/issues/446 maybe not

    - Add comment that `btrfs subvolume delete` is instantaneous, add references:
      see <https://www.man7.org/linux/man-pages/man8/btrfs-subvolume.8.html> or
      `btrfs-subvolume(8)` man page.
- Bridge SystemD timers and ntfy.sh
- Use `default.nixos.nix`/`mod.nixos.nix`?
- `hosts/base.nixos.nix` `hosts/server-common.nixos.nix`

## Low priority
- Add the Rust toolchain to the Nix devShell.