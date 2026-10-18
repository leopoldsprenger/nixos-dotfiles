{inputs, ...}: {
  flake.nixosModules.terminal-apps = {
    config,
    pkgs,
    lib,
    ...
  }: {
    options.modules.terminal-apps.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable terminal tools (yazi and btop) for user leo.";
    };

    config = lib.mkIf config.modules.terminal-apps.enable {
      home-manager.users.leo = {
        xdg.configFile = {
          "matugen/templates/btop.theme".source = ./btop/matugen.theme;
          "matugen/templates/yazi-flavor.toml".source = ./yazi/flavor.toml;
          "matugen/config.toml".text = ''

            [templates.btop]
            input_path = '/home/leo/.config/matugen/templates/btop.theme'
            output_path = '/home/leo/.config/btop/themes/matugen.theme'
            post_hook = '${pkgs.procps}/bin/pkill -USR2 -x btop || true'

            [templates.yazi]
            input_path = '/home/leo/.config/matugen/templates/yazi-flavor.toml'
            output_path = '/home/leo/.config/yazi/flavors/matugen.yazi/flavor.toml'
          '';
        };

        programs.yazi = {
          enable = true;
          enableZshIntegration = true;
          # Flavor is rendered by matugen into ~/.config/yazi/flavors/matugen.yazi
          theme.flavor = {
            dark = "matugen";
            light = "matugen";
          };
        };

        programs.btop = {
          enable = true;
          settings = {
            theme_background = false;
            color_theme = "/home/leo/.config/btop/themes/matugen.theme";
          };
        };

        programs.fastfetch = {
          enable = true;
          settings = {
            # Key / title colours use the terminal's ANSI palette, which kitty
            # takes from the matugen theme, so fastfetch follows the wallpaper.
            display.color = {
              keys = "blue";
              title = "blue";
            };

            # This is the exact out-of-the-box default module profile
            modules = [
              "title"
              "separator"
              "os"
              "host"
              "kernel"
              "uptime"
              "packages"
              "shell"
              "display"
              "de"
              "wm"
              "wmtheme"
              "theme"
              "icons"
              "font"
              "cursor"
              "terminal"
              "terminalfont"
              "cpu"
              "gpu"
              "memory"
              "swap"
              "disk"
              "localip"
              "battery"
              "poweradapter"
              "locale"
              "break"
              "colors"
            ];
          };
        };
      };
    };
  };
}
