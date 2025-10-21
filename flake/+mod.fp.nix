#! Various modules for miscellaneous Flake configurations.

{...}: {
  imports = [
      ./dev-shells.fp.nix
      ./systems.fp.nix
  ];
}