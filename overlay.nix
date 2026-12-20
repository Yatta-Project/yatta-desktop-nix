{ inputs }:
final: prev: {
  poisk = final.callPackage ./pkgs/poisk.nix {
    src = inputs.poisk;
  };

  pantheon = prev.pantheon.overrideScope (pfinal: pprev: {
    # 1. Wingpanel with integrated taskbar, avatar indicator, tray DBus services, and CSS hot-reload
    # Keep oldAttrs.patches so nixpkgs's indicators.patch still applies.
    wingpanel = pprev.wingpanel.overrideAttrs (oldAttrs: {
      src = inputs.wingpanel;
    });

    # 2. Unified Control Center capsule (replaces upstream quick-settings patches)
    wingpanel-quick-settings = pprev.wingpanel-quick-settings.overrideAttrs (oldAttrs: {
      src = inputs.quick-settings;
      patches = [ ];
    });

    # 3. Unified calendar & notification center
    # Keep oldAttrs.patches so nixpkgs's fix-paths.patch still applies.
    wingpanel-indicator-datetime = pprev.wingpanel-indicator-datetime.overrideAttrs (oldAttrs: {
      src = inputs.panel-datetime;
      buildInputs = (oldAttrs.buildInputs or [ ]) ++ [
        pprev.elementary-notifications
      ];
    });

    # 4. Keyboard layout indicator (hidden in greeter)
    # Keep oldAttrs.patches so nixpkgs's fix-paths.patch still applies.
    wingpanel-indicator-keyboard = pprev.wingpanel-indicator-keyboard.overrideAttrs (oldAttrs: {
      src = inputs.panel-keyboard;
    });

    # 5. Dock-free Gala with overview spacing fix and zero-strut support for smart hide
    gala = pprev.gala.overrideAttrs (oldAttrs: {
      src = inputs.gala;
      patches = [ ];
    });

    # 6. Desktop Switchboard plug: panel settings + optional Meson-integrated Poisk search settings page
    switchboard-plug-pantheon-shell = pprev.switchboard-plug-pantheon-shell.overrideAttrs (oldAttrs: {
      src = inputs.settings-desktop;
      mesonFlags = (oldAttrs.mesonFlags or [ ]) ++ [ "-Dpoisk=enabled" ];
      nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ prev.glib ];
      buildInputs = (map (p: if (p.pname or "") == "wingpanel" then pfinal.wingpanel else p) (oldAttrs.buildInputs or [ ])) ++ [
        final.poisk
        prev.libadwaita
        prev.libgee
      ];
      postInstall = (oldAttrs.postInstall or "") + ''
        mkdir -p $out/share/glib-2.0/schemas
        cp ${inputs.poisk}/data/io.github.mrlogiousbanana.poisk.gschema.xml $out/share/glib-2.0/schemas/
        glib-compile-schemas $out/share/glib-2.0/schemas || true
      '';
      postFixup = (oldAttrs.postFixup or "") + ''
        mkdir -p $out/share/glib-2.0/schemas
        cp ${inputs.poisk}/data/io.github.mrlogiousbanana.poisk.gschema.xml $out/share/glib-2.0/schemas/
        glib-compile-schemas $out/share/glib-2.0/schemas || true
      '';
    });

    switchboardPlugs = map (p:
      if (p.pname or "") == "switchboard-plug-pantheon-shell" then pfinal.switchboard-plug-pantheon-shell
      else p
    ) pprev.switchboardPlugs;

    switchboard-with-plugs = pprev.switchboard-with-plugs.override {
      switchboardPlugs = pfinal.switchboardPlugs;
    };

    # 7. Wingpanel indicator composition: Applications menu, Calendar/Notifications, Keyboard, Control Center
    wingpanelIndicators = [
      pfinal.wingpanel-applications-menu
      pfinal.wingpanel-indicator-datetime
      pfinal.wingpanel-indicator-keyboard
      pfinal.wingpanel-quick-settings
    ];
  });
}
