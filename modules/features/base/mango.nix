{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.mango = {
    pkgs,
    lib,
    config,
    ...
  }: let
    p = self.packages.${pkgs.stdenv.hostPlatform.system};
    rofi = lib.getExe' p.rofi "rofi";
    stride = lib.getExe config.programs.stride.package;
    polkitAgent = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
    osd = "${pkgs.swayosd}/bin/swayosd-client";
    kitty = "env LIBGL_ALWAYS_SOFTWARE=1 ${lib.getExe pkgs.kitty}";

    rawMangoConfigText = ''
      # --- Input ---
      repeat_rate=50
      repeat_delay=300

      # Dwindle Layout Setting
      dwindle_smart_split=0
      dwindle_drop_simple_split=1
      dwindle_manual_split=0
      tagrule=id:*,layout_name:dwindle

      # --- Aesthetics & Global Glaze Blur ---
      gappih=6
      gappiv=6
      gappoh=6
      gappov=6
      borderpx=1
      focuscolor=0x74c7ecb3
      bordercolor=0x31324466
      border_radius=15

      # Hide cursor
      cursor_hide_timeout=3
      cursor_hide_on_keypress=1

      # Blur settings
      blur=1
      blur_layer=1
      blur_optimized=1
      blur_params_num_passes=6
      blur_params_radius=3
      blur_params_noise=0.08
      blur_params_saturation=3

      # Standard opacity
      focused_opacity=0.93
      unfocused_opacity=0.93

      # Strip borders from all apps by default
      windowrule=isnoborder:1,appid:.*

      # --- App-Specific Glaze/Xray Mirror Rules ---

      # Firefox Picture-in-Picture
      windowrule=isfloating:1,appid:firefox,title:^Picture-in-Picture$

      # Firefox main windows
      windowrule=focused_opacity:1.0,unfocused_opacity:1.0,appid:firefox

      # Terminals & editors
      windowrule=focused_opacity:0.75,unfocused_opacity:0.75,appid:kitty

      # Floating helper windows (network TUI, bluetooth, volume mixer)
      windowrule=isfloating:1,width:900,height:560,appid:^float-tui$
      windowrule=isfloating:1,width:700,height:480,appid:.*blueman.*
      windowrule=isfloating:1,width:800,height:520,appid:.*pavucontrol.*

      windowrule=isfloating:1,appid:^stride-quick-capture$

      # --- Layer rules (bar, launcher, notifications, wallpaper) ---
      layerrule=noblur:1,noshadow:1,layer_name:awww-daemon
      layerrule=noanim:1,noblur:1,layer_name:selection
      layerrule=noanim:1,layer_name:swaync.*
      layerrule=noanim:1,layer_name:swayosd

      # --- Startup ---

      # Wallpaper daemon first; `wallpaper restore` re-applies the last wallpaper
      # and renders the matugen theme *before* the themed shell parts start,
      # so nothing races with the theme hooks.
      exec-once=${pkgs.awww}/bin/awww-daemon
      exec-once=${p.wallpaper}/bin/wallpaper restore; ${pkgs.swaynotificationcenter}/bin/swaync & ${pkgs.swayosd}/bin/swayosd-server & exec ${pkgs.waybar}/bin/waybar

      # Clipboard history, polkit agent, idle lock
      exec-once=${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store
      exec-once=${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store
      exec-once=${polkitAgent}
      exec-once=${pkgs.swayidle}/bin/swayidle -w timeout 600 '${pkgs.swaylock-effects}/bin/swaylock -f' before-sleep '${pkgs.swaylock-effects}/bin/swaylock -f'

      # Fcitx5 is started by the NixOS input-method module.
      # Do not start pkgs.fcitx5 manually here.

      # --- Keybinds ---

      bind=SUPER,Q,spawn_shell,${kitty}
      bind=SUPER,W,killclient
      bind=SUPER,Space,spawn,${rofi} -show drun
      bind=SUPER,period,spawn,${rofi} -show emoji
      bind=SUPER,equal,spawn,${rofi} -show calc
      bind=SUPER,B,spawn,${lib.getExe pkgs.firefox}
      bind=SUPER,E,spawn_shell,${kitty} -- yazi
      bind=SUPER,T,spawn,${stride} --gui
      bind=SUPER+SHIFT,T,spawn,${stride} --quick-capture

      # Wallpaper: pick (thumbnails) / wallhaven browser / next / random
      bind=SUPER,M,spawn,${p.wallpaper}/bin/wallpaper pick
      bind=SUPER+SHIFT,M,spawn,${p.wallhaven}/bin/wallhaven
      bind=SUPER,comma,spawn,${p.wallpaper}/bin/wallpaper next
      bind=SUPER+SHIFT,comma,spawn,${p.wallpaper}/bin/wallpaper random

      # Session
      bind=SUPER,P,spawn,${p.powermenu}/bin/powermenu
      bind=SUPER,L,spawn,${pkgs.swaylock-effects}/bin/swaylock -f

      # Clipboard history, file search, network / bluetooth / notification centre
      bind=SUPER+SHIFT,C,spawn,${p.clipboard}/bin/clipboard pick
      bind=SUPER,F,spawn,${p.files}/bin/files
      bind=SUPER,X,spawn_shell,${kitty} --class float-tui ${pkgs.networkmanager}/bin/nmtui
      bind=SUPER,Z,spawn,${pkgs.blueman}/bin/blueman-manager
      bind=SUPER,C,spawn,${pkgs.swaynotificationcenter}/bin/swaync-client -t -sw

      # Volume / brightness / media keys (with on-screen display)
      bindl=NONE,XF86AudioRaiseVolume,spawn,${osd} --output-volume raise
      bindl=NONE,XF86AudioLowerVolume,spawn,${osd} --output-volume lower
      bindl=NONE,XF86AudioMute,spawn,${osd} --output-volume mute-toggle
      bindl=NONE,XF86AudioMicMute,spawn,${osd} --input-volume mute-toggle
      bindl=NONE,XF86MonBrightnessUp,spawn,${osd} --brightness raise
      bindl=NONE,XF86MonBrightnessDown,spawn,${osd} --brightness lower
      bindl=NONE,XF86AudioPlay,spawn,${lib.getExe pkgs.playerctl} play-pause
      bindl=NONE,XF86AudioNext,spawn,${lib.getExe pkgs.playerctl} next
      bindl=NONE,XF86AudioPrev,spawn,${lib.getExe pkgs.playerctl} previous

      # --- Keyboard Layout / Input Method ---
      #
      # Super+Shift+I:
      #
      #   English QWERTY
      #       ↓
      #   German QWERTZ
      #       ↓
      #   Japanese / Mozc
      #       ↓
      #   English QWERTY
      #
      bind=SUPER+SHIFT,I,spawn,/run/current-system/sw/bin/fcitx5-cycle-layouts

      # --- Screenshots ---

      bind=SUPER+SHIFT,R,spawn,${p.screenshot}/bin/screenshot full
      bind=SUPER,R,spawn,${p.screenshot}/bin/screenshot region

      # --- Window Navigation ---

      bind=SUPER,Left,focusdir,left
      bind=SUPER,Right,focusdir,right
      bind=SUPER,Up,focusdir,up
      bind=SUPER,Down,focusdir,down

      bind=SUPER+SHIFT,Left,exchange_client,left
      bind=SUPER+SHIFT,Right,exchange_client,right
      bind=SUPER+SHIFT,Up,exchange_client,up
      bind=SUPER+SHIFT,Down,exchange_client,down

      # --- Layouts ---

      bind=SUPER+SHIFT,T,setlayout,dwindle
      bind=SUPER+SHIFT,S,setlayout,scroller
      bind=SUPER,N,switch_layout

      # --- Tag / Workspace Keybinds ---

      tag_num=5

      bind=SUPER,1,view,1
      bind=SUPER,2,view,2
      bind=SUPER,3,view,3
      bind=SUPER,4,view,4
      bind=SUPER,5,view,5

      bind=SUPER+SHIFT,1,tag,1
      bind=SUPER+SHIFT,2,tag,2
      bind=SUPER+SHIFT,3,tag,3
      bind=SUPER+SHIFT,4,tag,4
      bind=SUPER+SHIFT,5,tag,5

      # --- Animations ---

      animations=1
      layer_animations=1

      animation_duration_move=180
      animation_duration_open=160
      animation_duration_tag=140
      animation_duration_close=120
      animation_duration_focus=100

      # --- Theme (rendered by matugen, see features/theme) ---

      source-optional=~/.config/mango/matugen.conf
    '';

    mangoConfig = pkgs.writeText "mango-config.conf" rawMangoConfigText;
  in {
    imports = [
      inputs.mango.nixosModules.mango
    ];

    # Expose the raw configuration to other modules.
    #
    # display.nix currently consumes this as:
    #   config.internal.mangoRawConfig
    #
    options.internal.mangoRawConfig = lib.mkOption {
      type = lib.types.str;
      default = rawMangoConfigText;
      description = "Raw MangoWM configuration shared with other modules.";
    };

    config = {
      programs.mango.enable = true;
      programs.dconf.enable = true;

      # System-level Mango configuration.
      environment.etc."mango/config.conf".source = mangoConfig;

      # Home Manager Mango configuration.
      home-manager.users.leo = {
        dconf.enable = true;

        xdg.configFile."mango/config.conf".source = mangoConfig;

        # Wallpaper-derived colours, sourced at the end of the mango config.
        xdg.configFile."matugen/templates/mango.conf".text = ''
          bordercolor=0x{{colors.outline_variant.default.hex_stripped}}66
          focuscolor=0x{{colors.primary.default.hex_stripped}}b3
          rootcolor=0x{{colors.surface.default.hex_stripped}}ff
          urgentcolor=0x{{colors.error.default.hex_stripped}}ff
        '';
        xdg.configFile."matugen/config.toml".text = ''

          [templates.mango]
          input_path = '/home/leo/.config/matugen/templates/mango.conf'
          output_path = '/home/leo/.config/mango/matugen.conf'
          post_hook = '${config.programs.mango.package}/bin/mmsg dispatch reload_config || true'
        '';
      };
    };
  };
}
