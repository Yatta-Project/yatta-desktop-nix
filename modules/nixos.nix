{ overlay }:
{ config, lib, pkgs, ... }:
let
  cfg = config.services.yattaDesktop;
in
{
  options.services.yattaDesktop = {
    enable = lib.mkEnableOption "Yatta Desktop (modified Pantheon panel, Control Center, Poisk launcher, and dock-free Gala)";

    wayland = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use native pantheon-wayland as the default session.";
    };

    poisk.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install Poisk and enable its graphical-session user service.";
    };

    applyOverlay = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically apply the Yatta Desktop nixpkgs overlay.";
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = lib.mkIf cfg.applyOverlay [ overlay ];

    services.desktopManager.pantheon.enable = true;

    services.displayManager.defaultSession = lib.mkIf cfg.wayland "pantheon-wayland";
    services.xserver.displayManager.lightdm.extraSeatDefaults = lib.mkIf cfg.wayland (lib.mkDefault ''
      user-session=pantheon-wayland
    '');

    environment.pathsToLink = [ "/share/glib-2.0/schemas" ];

    environment.systemPackages = lib.mkIf cfg.poisk.enable [
      pkgs.poisk
    ];

    systemd.user.services.poisk = lib.mkIf cfg.poisk.enable {
      description = "Poisk Spotlight Search Launcher";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      path = [
        pkgs.fastfetch
        "/run/current-system/sw"
      ];
      environment = {
        DISPLAY = ":0";
        WAYLAND_DISPLAY = "wayland-0";
        DBUS_SESSION_BUS_ADDRESS = "unix:path=/run/user/%U/bus";
      };
      serviceConfig = {
        ExecStart = "${pkgs.poisk}/bin/poisk --background";
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };
  };
}
