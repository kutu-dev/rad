{...}: {
  imports = [
    ./base.nixos.nix
    ./installer.nixos.nix

    ./server-base.nixos.nix
    ./server-dev.nixos.nix
    ./server-prod.nixos.nix
  ];
}
