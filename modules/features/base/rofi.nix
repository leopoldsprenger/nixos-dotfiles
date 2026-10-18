{self, ...}: {
  perSystem = {
    pkgs,
    lib,
    config,
    ...
  }: let
    sh = name: deps: file:
      pkgs.writeShellScriptBin name ''
        export PATH=${lib.makeBinPath deps}:$PATH:/run/current-system/sw/bin
        ${builtins.readFile file}
      '';
  in {
    # rofi with the calculator and emoji plugins (modes `calc` and `emoji`).
    packages.rofi = pkgs.rofi.override {
      plugins = [pkgs.rofi-calc pkgs.rofi-emoji];
    };

    # Power menu: lock / logout / suspend / reboot / shutdown.
    packages.powermenu = sh "powermenu" [config.packages.rofi pkgs.swaylock-effects pkgs.procps pkgs.coreutils] ./rofi/powermenu.sh;

    # Fuzzy file search over $HOME (fd) that opens the result.
    packages.files = sh "files" (with pkgs; [config.packages.rofi fd file gnused coreutils xdg-utils zathura kitty]) ./rofi/files.sh;

    # Clipboard history (cliphist) in rofi.
    packages.clipboard = sh "clipboard" (with pkgs; [config.packages.rofi cliphist wl-clipboard coreutils]) ./rofi/clipboard.sh;
  };

  flake.nixosModules.rofi = {pkgs, ...}: let
    p = self.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    environment.systemPackages = [p.rofi p.powermenu p.files p.clipboard pkgs.cliphist pkgs.fd];

    home-manager.users.leo = {...}: {
      xdg.configFile = {
        "rofi/config.rasi".source = ./rofi/config.rasi;
        "rofi/launcher.rasi".source = ./rofi/launcher.rasi;
        "rofi/powermenu.rasi".source = ./rofi/powermenu.rasi;
        "rofi/wallpaper.rasi".source = ./rofi/wallpaper.rasi;

        "matugen/templates/rofi.rasi".source = ./rofi/matugen.rasi;
        "matugen/config.toml".text = ''

          [templates.rofi]
          input_path = '/home/leo/.config/matugen/templates/rofi.rasi'
          output_path = '/home/leo/.config/rofi/matugen.rasi'
        '';
      };
    };
  };
}
