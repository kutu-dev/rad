{...}: {
  imports = [
    ./ssh/+mod.nixos.nix
    ./boot/+mod.nixos.nix

    ./nixpkgs.nixos.nix
    ./nix-daemon.nixos.nix
    ./sudo.nixos.nix
    ./packages.nixos.nix
    ./users.nixos.nix
    ./secrets.nixos.nix
    ./audit.nixos.nix
    ./proc.nixos.nix
  ];
}
