{...}: {
  # PipeWire audio (volume widget in the bar, volume OSD, media keys).
  flake.nixosModules.audio = {pkgs, ...}: {
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };

    environment.systemPackages = [pkgs.pavucontrol];
  };
}
