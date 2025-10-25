{
  lib,
  config,
  inputs,
  ...
}: let
  cfg = config.rad.nixos;

  commonModules = [
    ./hosts/+mod.nixos.nix
    ./modules/+mod.nixos.nix

    inputs.disko.nixosModules.disko
    inputs.nixos-facter-modules.nixosModules.facter
    inputs.impermanence.nixosModules.impermanence
    inputs.sops-nix.nixosModules.sops
  ];

  nixosSystemWithHost = host:
    inputs.nixpkgs.lib.nixosSystem {
      modules =
        host
        |> lib.strings.splitString "."
        |> (x: ["rad" "hosts"] ++ x ++ ["enable"])
        |> (path: lib.attrsets.setAttrByPath path true)
        |> (x: commonModules ++ [x]);
    };
in {
  options.rad.nixos.enable = lib.mkEnableOption "Enable RAD NixOS configurations flake-parts module";

  config.flake.nixosConfigurations = lib.mkIf cfg.enable {
    dev = nixosSystemWithHost "server.dev";
    prod = nixosSystemWithHost "server.prod";

    installer = nixosSystemWithHost "installer";
  };
}
