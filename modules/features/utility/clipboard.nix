{...}: {
  # wl-clipboard + cliphist; the history picker lives in rofi (base/rofi.nix),
  # the watchers are started by mango.
  flake.nixosModules.clipboard = {pkgs, ...}: {
    home-manager.users.leo = {
      home.packages = with pkgs; [
        wl-clipboard
        cliphist
      ];
    };
  };
}
