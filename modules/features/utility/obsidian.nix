{...}: {
  flake.nixosModules.obsidian = {
    config,
    pkgs,
    ...
  }: {
    nixpkgs.config.allowUnfree = true;

    home-manager.users.leo = {
      programs.obsidian = {
        enable = true;
        vaults.notes = {
          target = "obsidian";
          # Use 'settings' here instead of 'defaultSettings'
          settings.app = {
            alwaysUpdateLinks = true;
            spellcheck = true;
          };
          # The snippet is rendered by matugen (see below)
          settings.appearance.enabledCssSnippets = ["matugen"];
        };
      };

      xdg.configFile."matugen/templates/obsidian.css".source = ./obsidian/matugen.css;
      xdg.configFile."matugen/config.toml".text = ''

        [templates.obsidian]
        input_path = '/home/leo/.config/matugen/templates/obsidian.css'
        output_path = '/home/leo/obsidian/.obsidian/snippets/matugen.css'
      '';
    };
  };
}
