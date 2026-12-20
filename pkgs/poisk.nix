{ lib
, stdenv
, meson
, ninja
, vala
, pkg-config
, glib
, wrapGAppsHook4
, gtk4
, libadwaita
, pantheon
, libgee
, json-glib
, sqlite
, wayland
, vte-gtk4
, src
}:

stdenv.mkDerivation {
  pname = "poisk";
  version = "1.1.0";

  inherit src;

  nativeBuildInputs = [
    meson
    ninja
    vala
    pkg-config
    glib
    wrapGAppsHook4
  ];

  buildInputs = [
    glib
    gtk4
    libadwaita
    pantheon.switchboard
    libgee
    json-glib
    sqlite
    wayland
    vte-gtk4
  ];

  mesonFlags = [ ];

  postInstall = ''
    # Remove compiled schemas if generated to avoid collision with switchboard-with-plugs in buildEnv
    rm -f $out/share/glib-2.0/schemas/gschemas.compiled
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set POISK_PLUGIN_DIR "$out/lib/poisk/plugins"
    )
  '';

  meta = with lib; {
    description = "Поиск (Poisk) — modular GTK4 application launcher and command palette for Pantheon and Linux";
    homepage = "https://github.com/Yatta-Project/poisk";
    license = licenses.gpl3Plus;
    platforms = platforms.linux;
    mainProgram = "poisk";
  };
}
