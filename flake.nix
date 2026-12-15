{
  description = "NixOS Minimal Installation ISO (nixos-unstable) with bcachefs support";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      bcachefsIso = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix"
          ./configuration.nix
        ];
      };
    in
    {
      nixosConfigurations.bcachefs-iso = bcachefsIso;

      packages.${system} = {
        iso = bcachefsIso.config.system.build.isoImage;
        default = self.packages.${system}.iso;
      };
    };
}
