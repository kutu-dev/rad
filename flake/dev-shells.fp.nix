{
  lib,
  config,
  flake-parts-lib,
  ...
}: let
  cfg = config.rad.devShells;
in {
  options.rad.devShells.enable = lib.mkEnableOption "Enable RAD devShells flake-parts module";

  options.perSystem = flake-parts-lib.mkPerSystemOption ({
    pkgs,
    inputs',
    ...
  }: {
    config.devShells.default = lib.mkIf cfg.enable (pkgs.mkShell {
      nativeBuildInputs = with pkgs;
        [
          nil
          nixd
          alejandra

          nixos-rebuild
          nixos-anywhere

          sops
          ssh-to-age
          yq
          tokei
        ]
        ++ [
          inputs'.compose2nix.packages.default
        ];
    });
  });
}
