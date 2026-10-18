{...}: {
  # Lock screen (swaylock-effects) and idle locking (swayidle, started by mango).
  flake.nixosModules.lock = {pkgs, ...}: {
    security.pam.services.swaylock = {};

    environment.systemPackages = [pkgs.swaylock-effects pkgs.swayidle];

    home-manager.users.leo = {...}: {
      xdg.configFile = {
        "matugen/templates/swaylock.conf".source = ./lock/swaylock.conf;
        "matugen/config.toml".text = ''

          [templates.swaylock]
          input_path = '/home/leo/.config/matugen/templates/swaylock.conf'
          output_path = '/home/leo/.config/swaylock/config'
        '';
      };
    };
  };
}
