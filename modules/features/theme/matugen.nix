{...}: {
  # matugen turns the current wallpaper into a Material You palette and renders
  # every registered template with it.
  #
  # Each themed module (kitty, gtk, waybar, ...) registers its own template by
  # appending a [templates.<name>] block to ~/.config/matugen/config.toml from
  # its own file, so each part stays self-contained. Templates live in
  # ~/.config/matugen/templates/. Run `wallpaper theme` to re-render everything.
  flake.nixosModules.matugen = {pkgs, ...}: {
    environment.systemPackages = [pkgs.matugen];

    home-manager.users.leo = {lib, ...}: {
      xdg.configFile."matugen/config.toml".text = lib.mkBefore ''
        [config]
        version_check = false
        caching = false
      '';

      # Named-colour list shared by every GTK-CSS consumer (waybar, swaync, ...).
      # Produces: @define-color <material_role> #rrggbb;
      xdg.configFile."matugen/templates/colors.css".text = ''
        <* for name, value in colors *>
        @define-color {{name}} {{value.default.hex}};
        <* endfor *>
      '';
    };
  };
}
