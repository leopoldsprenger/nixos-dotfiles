{...}: {
  flake.nixosModules.waybar = {
    pkgs,
    config,
    ...
  }: let
    # Nerd Font glyphs, decoded from JSON so no private-use characters live in this file.
    i = builtins.fromJSON ''
      {
        "nix": "\uf313", "cpu": "\uf2db", "ram": "\uf233",
        "wifi": "\uf1eb", "eth": "\uf0ac", "offline": "\uf06a",
        "bt": "\uf293", "btoff": "\uf294",
        "volup": "\uf028", "voldown": "\uf027", "mute": "\uf026",
        "sun": "\uf185", "moon": "\uf186",
        "bolt": "\uf0e7", "plug": "\uf1e6",
        "bat0": "\uf244", "bat1": "\uf243", "bat2": "\uf242", "bat3": "\uf241", "bat4": "\uf240",
        "bell": "\uf0f3", "bellslash": "\uf1f7",
        "music": "\uf001", "pause": "\uf04c", "tasks": "\uf0ae"
      }
    '';

    kitty = "env LIBGL_ALWAYS_SOFTWARE=1 ${pkgs.kitty}/bin/kitty";
    swaync-client = "${pkgs.swaynotificationcenter}/bin/swaync-client";
    swayosd-client = "${pkgs.swayosd}/bin/swayosd-client";
  in {
    # System services the bar's network / bluetooth / battery modules rely on.
    services.upower.enable = true;
    hardware.bluetooth.enable = true;
    services.blueman.enable = true;
    networking.networkmanager.enable = true;

    environment.systemPackages = [pkgs.waybar pkgs.networkmanager];

    home-manager.users.leo = {...}: {
      programs.waybar = {
        enable = true;
        # Started by mango (exec-once) after the theme is rendered.
        systemd.enable = false;

        settings.mainBar = {
          layer = "top";
          position = "top";
          height = 30;
          margin-top = 5;
          margin-left = 5;
          margin-right = 5;
          spacing = 0;
          reload_style_on_change = true;

          modules-left = ["custom/launcher" "memory" "cpu"];
          modules-center = ["ext/workspaces"];
          modules-right = [
            "mpris"
            "network"
            "bluetooth"
            "pulseaudio"
            "backlight"
            "battery"
            "clock"
            "custom/stride"
            "custom/notification"
          ];

          "custom/launcher" = {
            format = i.nix;
            tooltip = false;
            on-click = "${pkgs.rofi}/bin/rofi -show drun";
            on-click-right = "powermenu";
          };

          memory = {
            interval = 5;
            format = "${i.ram} {percentage}%";
            tooltip-format = "{used:0.1f} / {total:0.1f} GiB";
          };

          cpu = {
            interval = 2;
            format = "${i.cpu} {usage}%";
          };

          "ext/workspaces" = {
            format = " ";
            on-click = "activate";
            sort-by-id = true;
            ignore-hidden = false;
          };

          mpris = {
            format = "{player_icon} {dynamic}";
            format-paused = "{status_icon} {dynamic}";
            dynamic-order = ["title" "artist"];
            dynamic-len = 36;
            player-icons.default = i.music;
            status-icons.paused = i.pause;
            tooltip-format = "{title} - {artist} ({player})";
          };

          network = {
            format-wifi = "${i.wifi} {signalStrength}%";
            format-ethernet = i.eth;
            format-disconnected = i.offline;
            tooltip-format = "{ifname} via {gwaddr}";
            tooltip-format-wifi = "{essid} ({signalStrength}%)";
            on-click = "${kitty} --class float-tui ${pkgs.networkmanager}/bin/nmtui";
          };

          bluetooth = {
            format = i.bt;
            format-off = i.btoff;
            format-disabled = i.btoff;
            format-connected = "${i.bt} {num_connections}";
            tooltip-format = "{controller_alias}\t{controller_address}";
            tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{device_enumerate}";
            tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
            on-click = "${pkgs.blueman}/bin/blueman-manager";
          };

          pulseaudio = {
            format = "{icon} {volume}%";
            format-muted = i.mute;
            format-icons.default = [i.voldown i.volup];
            scroll-step = 5;
            on-click = "${pkgs.pavucontrol}/bin/pavucontrol";
            on-click-right = "${swayosd-client} --output-volume mute-toggle";
          };

          backlight = {
            format = "{icon} {percent}%";
            format-icons = [i.moon i.sun];
            on-scroll-up = "${swayosd-client} --brightness raise";
            on-scroll-down = "${swayosd-client} --brightness lower";
          };

          battery = {
            states = {
              warning = 30;
              critical = 15;
            };
            format = "{icon} {capacity}%";
            format-charging = "${i.bolt} {capacity}%";
            format-plugged = "${i.plug} {capacity}%";
            format-icons = [i.bat0 i.bat1 i.bat2 i.bat3 i.bat4];
          };

          clock = {
            format = "{:%a %d %b  %H:%M}";
            format-alt = "{:%Y-%m-%d}";
            tooltip-format = "<tt>{calendar}</tt>";
            calendar = {
              mode = "month";
              on-scroll = 1;
              format.today = "<b><u>{}</u></b>";
            };
            actions = {
              on-scroll-up = "shift_up";
              on-scroll-down = "shift_down";
            };
          };

          "custom/stride" = {
            format = i.tasks;
            tooltip-format = "Stride";
            on-click = "${config.programs.stride.package}/bin/stride --gui";
          };

          "custom/notification" = {
            tooltip = false;
            format = "{icon}";
            format-icons = {
              notification = "${i.bell}<span foreground='red'><sup>●</sup></span>";
              none = i.bell;
              dnd-notification = "${i.bellslash}<span foreground='red'><sup>●</sup></span>";
              dnd-none = i.bellslash;
              inhibited-notification = "${i.bell}<span foreground='red'><sup>●</sup></span>";
              inhibited-none = i.bell;
              dnd-inhibited-notification = "${i.bellslash}<span foreground='red'><sup>●</sup></span>";
              dnd-inhibited-none = i.bellslash;
            };
            return-type = "json";
            exec = "${swaync-client} -swb";
            on-click = "${swaync-client} -t -sw";
            on-click-right = "${swaync-client} -d -sw";
            escape = true;
          };
        };

        style = builtins.readFile ./waybar/style.css;
      };

      xdg.configFile = {
        "matugen/config.toml".text = ''

          [templates.waybar]
          input_path = '/home/leo/.config/matugen/templates/colors.css'
          output_path = '/home/leo/.config/waybar/matugen.css'
          post_hook = '${pkgs.procps}/bin/pkill -SIGUSR2 -x waybar || true'
        '';
      };
    };
  };
}
