{ inputs, ... }:
{
  flake.modules.nixos.style =
    { pkgs, ... }:
    {
      imports = [
        inputs.stylix.nixosModules.stylix
      ];

      stylix = {
        enable = true;
        base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/catppuccin-mocha.yaml";
        polarity = "dark";
        opacity = {
          desktop = 0.0;
          terminal = 0.85;
        };
        cursor = {
          name = "Bibata-Modern-Classic";
          package = pkgs.bibata-cursors;
          size = 24;
        };

        # TODO: remove when 27.05 support is official
        enableReleaseChecks = false;
      };
    };

  flake.modules.darwin.style = {
    imports = [
      inputs.stylix.darwinModules.stylix
    ];

    stylix = {
      enable = true;
      base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/catppuccin-mocha.yaml";
      polarity = "dark";
      opacity = {
        desktop = 0.0;
        terminal = 0.85;
      };
      # cursor = {
      #   name = "Bibata-Modern-Classic";
      #   package = pkgs.bibata-cursors;
      #   size = 24;
      # };
    };
  };

  flake.modules.homeManager.style =
    {
      pkgs,
      config,
      ...
    }:
    {
      stylix = {
        # FIXME: auto set this for home-manager standalone and nix-darwin
        enable = true;
        base16Scheme = "${inputs.stylix.inputs.tinted-schemes}/base16/catppuccin-mocha.yaml";
        polarity = "dark";
        targets = {
          # stylix's rofi module still sets the renamed `programs.rofi.font`
          # option; re-enable once https://github.com/nix-community/stylix/pull/2501 lands
          rofi.enable = false;
          # stylix's opencode module still sets `programs.opencode.tui`, which
          # OpenCode 2 ignores (it reads cli.json instead). Re-enable once the
          # target targets OpenCode 2.
          opencode.enable = false;
          # settings conflict
          river.enable = false;
        };
        icons =
          let
            name = "Papirus";
          in
          {
            enable = pkgs.stdenv.hostPlatform.isLinux;
            light = name;
            dark = name;
            package = pkgs.papirus-icon-theme;
          };
      };

      # TODO: upstream this to stylix?
      home.pointerCursor = rec {
        # name = "Bibata-Modern-Classic";
        # package = pkgs.bibata-cursors;
        inherit (config.wayland.windowManager.hyprland) enable;
        hyprcursor.enable = enable;
      };
    };
}
