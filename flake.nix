{
  description = "Intel IPU6 (AIQ) camera, complete for the Samsung Galaxy Book3 Ultra (NP960XFH) on NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Sensor driver (26 MHz) and ipu-bridge rotation quirk (flake=false,
    # imported by path from the module).
    samsung-fixes = {
      url = "github:Andycodeman/samsung-galaxy-book-linux-fixes";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      samsung-fixes,
    }:
    let
      system = "x86_64-linux";
      # ipu6-camera-bins is proprietary Intel binary redistribution.
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      halBook3Ultra = import ./nix/pkgs/ipu6ep-camera-hal-book3ultra.nix { inherit pkgs; };
    in
    {
      packages.${system} = {
        ipu6ep-camera-hal-book3ultra = halBook3Ultra;
        icamerasrc-ipu6ep-book3ultra = pkgs.gst_all_1.icamerasrc-ipu6ep.override {
          ipu6-camera-hal = halBook3Ultra;
        };
        default = halBook3Ultra;
      };

      overlays.default = final: prev: {
        ipu6ep-camera-hal-book3ultra = import ./nix/pkgs/ipu6ep-camera-hal-book3ultra.nix {
          pkgs = final;
        };
      };

      nixosModules.default = import ./nix/modules/default.nix samsung-fixes;

      # Minimal host proving the module evaluates and builds end to end.
      nixosConfigurations.example = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          self.nixosModules.default
          {
            nixpkgs.config.allowUnfree = true; # ipu6-camera-bins
            nixpkgs.hostPlatform = system;
            networking.hostName = "book3ultra-example";
            fileSystems."/" = {
              device = "/dev/null";
              fsType = "ext4";
            };
            boot.loader.grub.devices = [ "nodev" ];
            system.stateVersion = "26.11";
          }
        ];
      };

      checks.${system} = {
        hal = halBook3Ultra;
        icamerasrc = self.packages.${system}.icamerasrc-ipu6ep-book3ultra;
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
