{
  flake.modules.homeManager.desktop =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      programs.firefox = {
        configPath = "${config.xdg.configHome}/mozilla/firefox";
        profiles.default = {
          settings = {
            # DNS over HTTPS bypasses systemd-resolved and breaks split-horizon
            # zones (*.nortonweb.org, *.penguin). Use the system resolver.
            "network.trr.mode" = 5;
            "doh-rollout.disable-heuristics" = true;
            # Keep these local even if DoH is re-enabled later.
            "network.trr.excluded-domains" = "nortonweb.org,penguin";
          };

          search = {
            engines =
              let
                nix-icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                paramGen = lib.map (param: lib.foldl' lib.id lib.nameValuePair (lib.splitString "=" param));
              in
              {
                "Nix Packages" = {
                  urls = [
                    {
                      template = "https://search.nixos.org/packages";
                      params = paramGen [
                        "channel=unstable"
                        "query={searchTerms}"
                      ];
                    }
                  ];
                  icon = nix-icon;
                  definedAliases = [ "@np" ];
                };

                "NixOS Modules" = {
                  urls = [
                    {
                      template = "https://search.nixos.org/options";
                      params = paramGen [
                        "channel=unstable"
                        "query={searchTerms}"
                      ];
                    }
                  ];
                  icon = nix-icon;
                  definedAliases = [ "@nm" ];
                };

                "HomeManager Modules" = {
                  urls = [
                    {
                      template = "https://search.nixos.org/options";
                      params = paramGen [
                        "channel=unstable"
                        "query={searchTerms}"
                        "source=home_manager"
                      ];
                    }
                  ];
                  icon = nix-icon;
                  definedAliases = [ "@hm" ];
                };

                "NixOS Wiki" = {
                  urls = [
                    {
                      template = "https://wiki.nixos.org/index.php";
                      params = paramGen [
                        "search={searchTerms}"
                      ];
                    }
                  ];
                  icon = nix-icon;
                  definedAliases = [ "@nw" ];
                };

                "Noogle" = {
                  urls = [
                    {
                      template = "https://noogle.dev/q";
                      params = paramGen [
                        "term={searchTerms}"
                      ];
                    }
                  ];
                  icon = nix-icon;
                  definedAliases = [ "@no" ];
                };

                "Sourcegraph" = {
                  urls = [
                    {
                      template = "https://sourcegraph.com/search";
                      params = paramGen [
                        "q=context:global+{searchTerms}"
                      ];
                    }
                  ];
                  definedAliases = [ "@sg" ];
                };

                bing.metaData.hidden = true;
                ddg.metaData.hidden = true;
                wikipedia.metaData.alias = "@wiki";
                google.metaData.alias = "@g"; # builtin engines only support specifying one additional alias
              };
            force = true; # overwrite config on hm switch
          };
        };
      };

      stylix.targets.firefox.profileNames = [ "default" ];
    };

  persistence.programs.homeManager = {
    firefox = {
      directories = [
        ".config/mozilla/firefox"
        ".mozilla" # native-messaging-hosts
      ];
    };
  };
}
