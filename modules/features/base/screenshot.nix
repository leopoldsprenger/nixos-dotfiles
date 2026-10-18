{self, ...}: {
  perSystem = {
    pkgs,
    lib,
    ...
  }: {
    # screenshot region|full — saves to ~/Pictures/Screenshots, copies to the
    # clipboard and sends a notification.
    packages.screenshot = pkgs.writeShellScriptBin "screenshot" ''
      export PATH=${lib.makeBinPath (with pkgs; [grim slurp wl-clipboard libnotify coreutils])}:$PATH:/run/current-system/sw/bin
      ${builtins.readFile ./screenshot/screenshot.sh}
    '';
  };

  flake.nixosModules.screenshot = {pkgs, ...}: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.screenshot
      pkgs.grim
      pkgs.slurp
    ];
  };
}
