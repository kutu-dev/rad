{
  nixConfig = {
    abort-on-warn = true;
    extra-experimental-features = ["pipe-operators"];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

    flake-parts.url = "github:hercules-ci/flake-parts";

    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    impermanence.url = "github:nix-community/impermanence";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    compose2nix.url = "github:aksiksi/compose2nix/v0.3.3";
    compose2nix.inputs.nixpkgs.follows = "nixpkgs";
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
