{...}: {
  # Notification centre (swaync) and volume / brightness OSD (swayosd).
  # Both are started by mango (exec-once) after the theme is rendered.
  flake.nixosModules.notifications = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      swaynotificationcenter
      swayosd
      libnotify
      playerctl
      brightnessctl
    ];

    home-manager.users.leo = {...}: {
      xdg.configFile = {
        "swaync/config.json".text = builtins.toJSON {
          positionX = "right";
          positionY = "top";
          layer = "overlay";
          control-center-layer = "top";
          layer-shell = true;
          cssPriority = "user";
          control-center-margin-top = 8;
          control-center-margin-right = 8;
          control-center-margin-bottom = 8;
          control-center-margin-left = 8;
          control-center-width = 420;
          notification-window-width = 400;
          notification-icon-size = 48;
          timeout = 8;
          timeout-low = 4;
          timeout-critical = 0;
          fit-to-screen = true;
          keyboard-shortcuts = true;
          image-visibility = "when-available";
          transition-time = 150;
          hide-on-clear = true;
          hide-on-action = true;
          widgets = ["title" "dnd" "mpris" "volume" "notifications"];
          widget-config = {
            title = {
              text = "Notifications";
              clear-all-button = true;
              button-text = "Clear";
            };
            dnd.text = "Do Not Disturb";
            mpris = {
              image-size = 80;
              image-radius = 12;
            };
            volume.label = "Vol";
          };
        };
        "swaync/style.css".source = ./notifications/swaync.css;

        "matugen/templates/swayosd.css".source = ./notifications/swayosd.css;
        "matugen/config.toml".text = ''

          [templates.swaync]
          input_path = '/home/leo/.config/matugen/templates/colors.css'
          output_path = '/home/leo/.config/swaync/matugen.css'
          post_hook = '${pkgs.swaynotificationcenter}/bin/swaync-client --reload-css || true'

          [templates.swayosd]
          input_path = '/home/leo/.config/matugen/templates/swayosd.css'
          output_path = '/home/leo/.config/swayosd/style.css'
          post_hook = '${pkgs.procps}/bin/pkill -x swayosd-server && ${pkgs.util-linux}/bin/setsid -f ${pkgs.swayosd}/bin/swayosd-server || true'
        '';
      };
    };
  };
}
