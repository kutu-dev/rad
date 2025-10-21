{
  lib,
  config,
  inputs,
  ...
}: let
  cfg = config.rad.nixos;

  modules = [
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
        modules
        ++ [
          {
            rad.hosts.${host}.enable = true;
          }
        ];
    };
in {
  options.rad.nixos.enable = lib.mkEnableOption "Enable RAD NixOS configurations flake-parts module";

  config.flake.nixosConfigurations = lib.mkIf cfg.enable {
    dev = nixosSystemWithHost "dev";
    prod = nixosSystemWithHost "prod";

    installer = nixosSystemWithHost "installer";
  };
}
