# yatta-desktop-nix

Nix Flake packaging the **Yatta Project** modifications to Pantheon Desktop:
a unified Wingpanel with integrated taskbar and Control Center capsule, unified calendar/notifications, **Poisk** modular launcher with Switchboard integration, and dock-free Gala.

## Component Repositories

| Package | Repository | Branch | Base Version |
| :--- | :--- | :--- | :--- |
| `poisk` | [`Yatta-Project/poisk`](https://github.com/Yatta-Project/poisk) | `main` | `1.1.0` |
| `wingpanel` | [`Yatta-Project/wingpanel`](https://github.com/Yatta-Project/wingpanel) | `yatta` | `8.0.4` |
| `wingpanel-quick-settings` | [`Yatta-Project/quick-settings`](https://github.com/Yatta-Project/quick-settings) | `yatta` | `1.4.0` |
| `wingpanel-indicator-datetime` | [`Yatta-Project/panel-datetime`](https://github.com/Yatta-Project/panel-datetime) | `yatta` | `2.4.2` |
| `wingpanel-indicator-keyboard` | [`Yatta-Project/panel-keyboard`](https://github.com/Yatta-Project/panel-keyboard) | `yatta` | `2.4.2` |
| `switchboard-plug-pantheon-shell` | [`Yatta-Project/settings-desktop`](https://github.com/Yatta-Project/settings-desktop) | `yatta` | `8.3.0` |
| `gala` | [`Yatta-Project/gala`](https://github.com/Yatta-Project/gala) | `yatta` | `8.6.2` |

Each Pantheon fork keeps `main` as a clean mirror of upstream `elementary/*`. All Yatta modifications live in the `yatta` branch (default branch) and are tagged `<upstream-ver>-yatta.<n>`.

## Usage in NixOS Flake

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    yatta-desktop = {
      url = "github:Yatta-Project/yatta-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, yatta-desktop, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        yatta-desktop.nixosModules.default
        {
          services.yattaDesktop.enable = true;
        }
      ];
    };
  };
}
```

### Options

- `services.yattaDesktop.enable` (`false`) — enables Pantheon with the Yatta overlay.
- `services.yattaDesktop.wayland` (`true`) — defaults to the native `pantheon-wayland` session.
- `services.yattaDesktop.poisk.enable` (`true`) — installs `pkgs.poisk` and enables its `systemd --user` service.
- `services.yattaDesktop.applyOverlay` (`true`) — automatically registers `overlays.default`.

## Binary Cache (Cachix)

The CI workflow automatically pushes built derivations to Cachix when the `CACHIX_AUTH_TOKEN` repository secret is configured.
