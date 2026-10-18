{inputs, ...}: {
  flake.nixosModules.qt = {
    config,
    pkgs,
    lib,
    ...
  }: {
    # REPARIERT TERMINAL & MANGO: Setzt die Variable systemweit auf NixOS-Ebene.
    # Das gilt für ALLE Shells, Terminals und WM-Prozesse ab dem Boot.
    environment.sessionVariables = {
      QT_QPA_PLATFORMTHEME = "qt6ct";
    };

    home-manager.users.leo = let
      # Funktion zur dynamischen Generierung der Konfig inklusive des richtigen Pfads
      makeQtctSettings = version: {
        Appearance = {
          ColorScheme = "matugen";
          custom_palette = true;
          style = "Fusion";
          color_scheme_path = "/home/leo/.config/${version}/colors/matugen.conf";
        };
        Settings = {
          StandardDialogs = "GTK3";
        };
      };
    in {
      home.packages = with pkgs; [
        kdePackages.qt6ct # Konfigurationswerkzeug für Qt6
        libsForQt5.qt5ct # Konfigurationswerkzeug für Qt5
        kdePackages.qqc2-desktop-style # Essentiell für QML/KColorScheme-Kompatibilität
      ];

      # 1. Native Home-Manager Qt-Steuerung
      qt = {
        enable = true;
        platformTheme.name = "qtct"; # Konfiguriert Qt5 und Qt6 parallel
        style.name = "fusion"; # Erzwingt den Fusion-Stil nativ
      };

      # Erzwingt die Variable auch innerhalb der User-Session (Home-Manager Absicherung)
      home.sessionVariables = {
        QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
      };

      systemd.user.sessionVariables = {
        QT_QPA_PLATFORMTHEME = lib.mkForce "qt6ct";
      };

      # 2. Qt-Farbpaletten (matugen); Qt-Apps laden sie beim Start
      xdg.configFile = {
        "matugen/templates/qt5ct.colors".source = ./qt/qt5ct.colors;
        "matugen/templates/qt6ct.colors".source = ./qt/qt6ct.colors;
        "matugen/config.toml".text = ''

          [templates.qt6ct]
          input_path = '/home/leo/.config/matugen/templates/qt6ct.colors'
          output_path = '/home/leo/.config/qt6ct/colors/matugen.conf'

          [templates.qt5ct]
          input_path = '/home/leo/.config/matugen/templates/qt5ct.colors'
          output_path = '/home/leo/.config/qt5ct/colors/matugen.conf'
        '';
      };

      # 3. Standard-Auswahl ohne doppelte Sektionen generieren
      xdg.configFile."qt6ct/qt6ct.conf".text = (lib.generators.toINI {}) (makeQtctSettings "qt6ct");
      xdg.configFile."qt5ct/qt5ct.conf".text = (lib.generators.toINI {}) (makeQtctSettings "qt5ct");
    };
  };
}
