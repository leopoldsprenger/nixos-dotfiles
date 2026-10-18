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
    # wallpaper set|next|prev|random|pick|restore|theme|init|current|list
    packages.wallpaper =
      sh "wallpaper" (with pkgs; [
        awww
        matugen
        config.packages.rofi
        imagemagick
        coreutils
        findutils
        util-linux
        procps
      ])
      ./wallpaper/wallpaper.sh;

    # Search wallhaven.cc, preview in rofi, download into resources/wallpapers.
    packages.wallhaven =
      sh "wallhaven" (with pkgs; [
        config.packages.rofi
        config.packages.wallpaper
        curl
        jq
        libnotify
        coreutils
      ])
      ./wallpaper/wallhaven.sh;
  };

  flake.nixosModules.wallpaper = {pkgs, ...}: let
    wallpaper = self.packages.${pkgs.stdenv.hostPlatform.system}.wallpaper;
    wallhaven = self.packages.${pkgs.stdenv.hostPlatform.system}.wallhaven;
  in {
    environment.systemPackages = [pkgs.awww wallpaper wallhaven];

    home-manager.users.leo = {
      lib,
      config,
      ...
    }: {
      # home-manager-leo.service runs at every boot *before* the greeter, so this
      # only runs when the matugen config changed, without hooks, time-limited.
      home.activation.matugenInit = lib.hm.dag.entryAfter ["linkGeneration"] ''
        stamp="$HOME/.local/state/wallpaper/theme-stamp"
        want="${config.xdg.configFile."matugen/config.toml".source}"
        if [ "$(cat "$stamp" 2>/dev/null)" != "$want" ]; then
          if $DRY_RUN_CMD ${pkgs.coreutils}/bin/timeout 60 ${wallpaper}/bin/wallpaper init; then
            $DRY_RUN_CMD mkdir -p "$(dirname "$stamp")"
            $DRY_RUN_CMD sh -c "printf '%s' '$want' > '$stamp'"
          fi
        fi
      '';
    };
  };
}
