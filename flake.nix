{
  description = "Tsinghua University network authentication script";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
    in
    {
      nixosModules.default = import ./module.nix;

      overlays.default = final: _prev: {
        tunet-bash = final.callPackage ./package.nix { };
      };

      packages = forAllSystems (system: rec {
        tunet-bash = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
        default = tunet-bash;
      });

      apps = forAllSystems (
        system:
        let
          pkg = self.packages.${system}.tunet-bash;
        in
        rec {
          tunet-bash = {
            type = "app";
            program = lib.getExe pkg;
            meta = {
              inherit (pkg.meta) description;
            };
          };
          default = tunet-bash;
        }
      );
    };
}
