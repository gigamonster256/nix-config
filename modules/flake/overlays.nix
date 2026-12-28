{ inputs, ... }:
{
  nixpkgs.overlays = builtins.attrValues inputs.self.overlays;

  flake.overlays = {
    # This one contains whatever you want to overlay
    # You can change versions, add patches, set compilation flags, anything really.
    # https://nixos.wiki/wiki/Overlays
    modifications =
      final: prev:
      let
        # https://github.com/NixOS/nixpkgs/pull/607909
        # includes extensive security fixes
        # TODO: remove when the PR is merged
        triliumVersion = "0.109.0";
      in
      {
        trilium-desktop =
          assert prev.lib.versionAtLeast triliumVersion prev.trilium-desktop.version;
          prev.trilium-desktop.overrideAttrs (_prevAttrs: {
            version = triliumVersion;
            src = final.fetchurl {
              url = "https://github.com/TriliumNext/Trilium/releases/download/v${triliumVersion}/TriliumNotes-v${triliumVersion}-linux-x64.zip";
              hash = "sha256-U7F0IHhGED+lciqgJD6vZO0JHOt2IIsh29o5khNLkJI=";
            };
          });

        # hyprlock gives up on fingerprint auth for the rest of the lock screen
        # when fprintd has no device yet, which happens when resuming from
        # hibernate before the reader is re-enumerated. The patch makes it retry
        # for a few seconds instead. Drop it once the fix is upstream.
        hyprlock = prev.hyprlock.overrideAttrs (prevAttrs: {
          patches = (prevAttrs.patches or [ ]) ++ [ ../../pkgs/hyprlock-fprint-resume.patch ];
        });
      }
      // prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
        # Stylix sets QT_STYLE_OVERRIDE=kvantum (a QtWidgets QStyle name), but
        # librepods uses Qt Quick Controls, which treats the same variable as a
        # QML style module name. There is no "kvantum" QML module, so Main.qml
        # fails to load and librepods then segfaults dereferencing the missing
        # root object. Strip it in the Qt wrapper so every launch path is fixed.
        # https://github.com/librepods-org/librepods/issues/753
        # TODO: patch upstream
        librepods = prev.librepods.overrideAttrs (prevAttrs: {
          qtWrapperArgs = (prevAttrs.qtWrapperArgs or [ ]) ++ [
            "--unset"
            "QT_STYLE_OVERRIDE"
          ];
        });
      };

    # # induced by https://github.com/NixOS/nixpkgs/pull/385341 and backports to 24.11
    # # using the --unpack hash
    # electron_shananagains = final: prev: {
    #   electron_35 = prev.electron_35.overrideAttrs (prevAttrs: {
    #     passthru.headers =
    #       let
    #         headersFetcher =
    #           vers: hash:
    #           final.fetchurl {
    #             url = "https://artifacts.electronjs.org/headers/dist/v${vers}/node-v${vers}-headers.tar.gz";
    #             sha256 = hash;
    #           };
    #       in
    #       # nix-prefetch-url url (not using --unpack)
    #       headersFetcher prevAttrs.version "19b6amp8cqhgmif5rmgi7vayyr8m7mh8b179s3f4azxyzfis192z";
    #   });
    # };

    # # When applied, the unstable nixpkgs set (declared in the flake inputs) will
    # # be accessible through 'pkgs.unstable'
    # unstable-packages = final: _prev: {
    #   unstable = import inputs.nixpkgs-unstable {
    #     inherit (final) system;
    #     config.allowUnfree = true;
    #   };
    # };

    # flake-schemas = final: prev: {
    #   # 2.27 is used in the flake-schema as the base
    #   # but has been removed from nixpkgs so use 2.28 derivation
    #   nix = prev.nixVersions.nix_2_28.overrideAttrs (_prevAttrs: {
    #     version = "2.27-flake-schemas";
    #     src = final.fetchFromGitHub {
    #       owner = "DeterminateSystems";
    #       repo = "nix-src";
    #       rev = "flake-schemas";
    #       hash = "sha256-Yy1Cd3Xm4UJTctYsVQfD5jY5z7pVncvLu8cq0cjjYT4=";
    #     };
    #   });
    # };
  };
}
