{
  description = "Hypr stack aggregator";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    hyprwayland-scanner = {
      url = "github:hyprwm/hyprwayland-scanner";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    hyprgraphics = {
      url = "github:hyprwm/hyprgraphics";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.hyprutils.follows = "hyprutils";
    };
    aquamarine = {
      url = "github:hyprwm/aquamarine";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.hyprutils.follows = "hyprutils";
      inputs.hyprwayland-scanner.follows = "hyprwayland-scanner";
    };
    hyprwire = {
      url = "github:hyprwm/hyprwire";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.hyprutils.follows = "hyprutils";
    };
    hyprutils = {
      url = "github:hyprwm/hyprutils";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    hyprlang = {
      url = "github:hyprwm/hyprlang";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.hyprutils.follows = "hyprutils";
    };
    hyprtoolkit = {
      url = "github:hyprwm/hyprtoolkit";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        hyprutils.follows = "hyprutils";
        hyprlang.follows = "hyprlang";
        aquamarine.follows = "aquamarine";
        hyprgraphics.follows = "hyprgraphics";
        hyprwayland-scanner.follows = "hyprwayland-scanner";
      };
    };
    hyprland-guiutils = {
      url = "github:hyprwm/hyprland-guiutils";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        aquamarine.follows = "aquamarine";
        hyprgraphics.follows = "hyprgraphics";
        hyprlang.follows = "hyprlang";
        hyprtoolkit.follows = "hyprtoolkit";
        hyprutils.follows = "hyprutils";
        hyprwayland-scanner.follows = "hyprwayland-scanner";
      };
    };

    hyprland = {
      url = "https://github.com/hyprwm/Hyprland.git";
      inputs = {
        pre-commit-hooks.follows = "";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        hyprwayland-scanner.follows = "hyprwayland-scanner";
        hyprgraphics.follows = "hyprgraphics";
        aquamarine.follows = "aquamarine";
        hyprutils.follows = "hyprutils";
        hyprlang.follows = "hyprlang";
        hyprland-guiutils.follows = "hyprland-guiutils";
        hyprwire.follows = "hyprwire";
        hyprtoolkit.follows = "hyprtoolkit";
      };
      type = "git";
      submodules = true;
    };
    hyprlauncher = {
      url = "github:hyprwm/hyprlauncher";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        hyprwayland-scanner.follows = "hyprwayland-scanner";
        hyprgraphics.follows = "hyprgraphics";
        aquamarine.follows = "aquamarine";
        hyprwire.follows = "hyprwire";
        hyprutils.follows = "hyprutils";
        hyprlang.follows = "hyprlang";
        hyprtoolkit.follows = "hyprtoolkit";
      };
    };
    hyprscreenshot = {
      url = "github:hyprwm/hyprscreenshot";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        aquamarine.follows = "aquamarine";
        hyprgraphics.follows = "hyprgraphics";
        hyprtoolkit.follows = "hyprtoolkit";
        hyprutils.follows = "hyprutils";
      };
    };
  };

  outputs = {
    self,
    nixpkgs,
    systems,
    hyprland,
    hyprland-guiutils,
    hyprlauncher,
    hyprscreenshot,
    ...
  }: let
    eachSystem = nixpkgs.lib.genAttrs (import systems);
  in {
    overlays.default = _final: prev: {
      inherit (self.packages.${prev.stdenv.hostPlatform.system}) xdg-desktop-portal-hyprland hyprlauncher hyprscreenshot hyprland;
    };

    packages = eachSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      hyprlandPackage = hyprland.packages.${system}.hyprland.override {
        inherit (hyprland-guiutils.packages.${system}) hyprland-guiutils;
      };
    in
      hyprland.packages.${system}
      // hyprlauncher.packages.${system}
      // {
        inherit (hyprscreenshot.packages.${system}) hyprscreenshot;

        # Drop when upstream propagates pangocairo for hyprtoolkit consumers.
        hyprlauncher = hyprlauncher.packages.${system}.hyprlauncher.overrideAttrs (oldAttrs: {
          buildInputs = (oldAttrs.buildInputs or []) ++ [pkgs.pango];
        });

        hyprland = hyprlandPackage.overrideAttrs (_oldAttrs: {
          src = hyprland;
        });
      });
  };
}
