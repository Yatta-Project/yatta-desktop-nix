{
  description = "Yatta Desktop — custom Pantheon panel, Control Center, Poisk launcher, and dock-free Gala for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    poisk = {
      url = "github:Yatta-Project/poisk/main";
      flake = false;
    };
    wingpanel = {
      url = "github:Yatta-Project/wingpanel/yatta";
      flake = false;
    };
    quick-settings = {
      url = "github:Yatta-Project/quick-settings/yatta";
      flake = false;
    };
    panel-datetime = {
      url = "github:Yatta-Project/panel-datetime/yatta";
      flake = false;
    };
    panel-keyboard = {
      url = "github:Yatta-Project/panel-keyboard/yatta";
      flake = false;
    };
    settings-desktop = {
      url = "github:Yatta-Project/settings-desktop/yatta";
      flake = false;
    };
    gala = {
      url = "github:Yatta-Project/gala/yatta";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      overlay = import ./overlay.nix { inherit inputs; };
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ overlay ];
      };
      packageSet = {
        inherit (pkgs) poisk;
        inherit (pkgs.pantheon)
          wingpanel
          wingpanel-quick-settings
          wingpanel-indicator-datetime
          wingpanel-indicator-keyboard
          switchboard-plug-pantheon-shell
          switchboard-with-plugs
          gala
          wingpanel-with-indicators
          ;
      };
    in
    {
      overlays.default = overlay;

      nixosModules = {
        yatta-desktop = import ./modules/nixos.nix { inherit overlay; };
        default = self.nixosModules.yatta-desktop;
      };

      packages.${system} = packageSet;
      checks.${system} = packageSet;
    };
}
