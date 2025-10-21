{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      debug = true;
      imports = [
        ./flake/+mod.fp.nix
        ./nixos/+mod.fp.nix
      ];

      rad = {
        systems.enable = true;
        devShells.enable = true;

        nixos.enable = true;
      };
    };
}
