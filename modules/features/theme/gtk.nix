{inputs, ...}: {
  flake.nixosModules.gtk = {
    config,
    pkgs,
    lib,
    ...
  }: {
    home-manager.users.leo = {
      home.packages = with pkgs; [
        adw-gtk3
        nwg-look
      ];

      home.file = {
        # FÜR GTK3 (Klassische Apps wie galculator):
        # adw-gtk3 benötigt den Import im übergeordneten Theme-Ordner, um CSS-Variablen korrekt anzuwenden
        ".config/gtk-3.0/gtk.css".text = ''
          /* Fix für ältere GTK3-Apps, die Farb-Klassen ignorieren */
          @import url("${pkgs.adw-gtk3}/share/themes/adw-gtk3-dark/gtk-3.0/gtk.css");

          /* Wallpaper-Farben (matugen) zuletzt, damit sie gewinnen */
          @import url("matugen.css");
        '';

        # FÜR GTK4 (Moderne Apps wie Baobab):
        ".config/gtk-4.0/gtk.css".text = ''
          @import url("matugen.css");
        '';
      };

      # matugen: named colours for adw-gtk3 / libadwaita, re-applied live by
      # toggling the GTK theme so running apps reload their CSS.
      xdg.configFile = {
        "matugen/templates/gtk.css".source = ./gtk/matugen.css;
        "matugen/config.toml".text = ''

          [templates.gtk3]
          input_path = '/home/leo/.config/matugen/templates/gtk.css'
          output_path = '/home/leo/.config/gtk-3.0/matugen.css'
          post_hook = '${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface gtk-theme Adwaita && ${pkgs.glib}/bin/gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark || true'

          [templates.gtk4]
          input_path = '/home/leo/.config/matugen/templates/gtk.css'
          output_path = '/home/leo/.config/gtk-4.0/matugen.css'
        '';
      };

      # Native Home-Manager Verwaltung für GTK nutzen statt reinem dconf
      gtk = {
        enable = true;
        theme = {
          name = "adw-gtk3-dark";
          package = pkgs.adw-gtk3;
        };
      };

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          gtk-theme = "adw-gtk3-dark";
          color-scheme = "prefer-dark";
        };
      };
    };
  };
}
