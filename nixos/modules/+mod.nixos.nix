{...}: {
  imports = [
    ./boot/+mod.nixos.nix
    ./containers/+mod.nixos.nix
    ./ssh/+mod.nixos.nix

    ./audit.nixos.nix
    ./docker.nixos.nix
    ./etc.nixos.nix
    ./nixpkgs.nixos.nix
    ./nix-daemon.nixos.nix
    ./sudo.nixos.nix
    ./packages.nixos.nix
    ./users.nixos.nix
    ./secrets.nixos.nix
    ./proc.nixos.nix
  ];
}
