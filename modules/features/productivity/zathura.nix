{...}: {
  flake.nixosModules.zathura = {pkgs, ...}: {
    home-manager.users.leo = {
      home.packages = with pkgs; [
        zathura
        xdotool
      ];

      xdg.configFile = {
        # Colours are rendered by matugen into ~/.config/zathura/matugen-colors
        "zathura/zathurarc".text = ''
          include matugen-colors
          set recolor true
        '';

        "matugen/templates/zathura".source = ./zathura/matugen-colors;
        "matugen/config.toml".text = ''

          [templates.zathura]
          input_path = '/home/leo/.config/matugen/templates/zathura'
          output_path = '/home/leo/.config/zathura/matugen-colors'
        '';
      };
    };
  };
}
