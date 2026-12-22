{
  autoUpdatePackages.lichii = {
    extraArgs = [
      "--subpackage"
      "nxformat"
    ];
  };

  packages.lichii =
    {
      applyPatches,
      lib,
      llvmPackages_23,
      srcOnly,
      fetchFromGitHub,
      fetchzip,
      libarchive,
      writableTmpDirAsHomeHook,
      xz,
      cmake,
      ninja,
      pkg-config,
      python3,
      glslang,
      boost,
      catch2_3,
      cpp-jwt,
      cubeb,
      enet,
      ffmpeg-headless,
      fmt,
      frozen-containers,
      gamemode,
      httplib,
      kdePackages,
      libopus,
      libusb1,
      lz4,
      nlohmann_json,
      nxformat,
      oaknut,
      openssl,
      pipewire,
      qt6,
      sdl3,
      simpleini,
      sirit,
      spirv-headers,
      spirv-tools,
      vulkan-headers,
      vulkan-loader,
      vulkan-memory-allocator,
      vulkan-utility-libraries,
      wrapGAppsHook3,
      xbyak,
      xxhash,
      zlib,
      withPgo ? true,
    }:
    let
      version = "715";

      src = fetchFromGitHub {
        owner = "zortos293";
        repo = "Lichii";
        tag = "build-${version}";
        hash = "sha256-D36vXwcvu13KvbZGhQQ1nG56qfP5Bv06OV49sZft6gY=";
      };

      zbicSrc = fetchFromGitHub {
        owner = "kinnay";
        repo = "zbic";
        rev = "11b08f2712264bbed731545085cbd9702096ceb7";
        hash = "sha256-pHvxa1gkUvQo6mUgmLWtj1kcu01BLdGmttZyb8ZAj/o=";
      };

      reshadeSrc = fetchFromGitHub {
        owner = "crosire";
        repo = "reshade";
        tag = "v6.8.0";
        hash = "sha256-K6QC7CLqy8M318n9WbuqGvcRF9g9abvDD/xbr7T+nXo=";
      };

      xzSrc = srcOnly xz;

      # nxformat's prebuilt static_nozstd library still references the
      # deprecated ZSTD_copyCCtx/ZSTD_copyDCtx entry points, which zstd 1.6.0
      # removed. Upstream pins zstd before 1.6, so keep using 1.5.7 here.
      zstdSrc = fetchFromGitHub {
        owner = "facebook";
        repo = "zstd";
        tag = "v1.5.7";
        hash = "sha256-tNFWIT9ydfozB8dWcmTMuZLCQmQudTFJIkSr0aG7S44=";
      };

      # Upstream's own tzdb archive (matches the cpmfile pin). The one shipped
      # by nixpkgs' eden package has a larger binaryList.txt that exceeds the
      # 0x2800-byte scratch buffer the time-zone binary reader uses.
      tzdbSrc = fetchzip {
        url = "https://git.eden-emu.dev/eden-emu/tzdb_to_nx/releases/download/230326/230326.tar.gz";
        hash = "sha256-d9pC/IcarSjvab+c2kMadCBc+1KkAoe2WG1K9+YtSvo=";
      };

      # Upstream builds libarchive from source (with only LZMA enabled) and
      # applies its own 7z dictionary-limit patch, so pre-apply that patch here
      # and point CPM at the result.
      libarchiveSrc = applyPatches {
        inherit (libarchive) src;
        patches = [ "${src}/.patch/libarchive/0001-7zip-dictionary-limit.patch" ];
      };
    in
    llvmPackages_23.stdenv.mkDerivation (finalAttrs: {
      pname = "lichii";
      inherit version src;

      strictDeps = true;
      doCheck = true;

      # The tests derive their default config/data paths from $HOME and expect
      # to be able to create them, but the sandbox's HOME is not writable.
      # The iidb_artwork test also needs Qt's WebP plugin, which only gets onto
      # QT_PLUGIN_PATH through the (unused here) Qt wrapper.
      preCheck = ''
        export QT_PLUGIN_PATH="${qt6.qtimageformats}/lib/qt-6/plugins''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
      '';

      # Makes list attributes (cmakeFlags) real bash arrays, so flags containing
      # spaces stay a single argument in the CMake hook.
      __structuredAttrs = true;

      nativeBuildInputs = [
        cmake
        ninja
        glslang
        pkg-config
        python3
        qt6.qttools
        qt6.wrapQtAppsHook
        wrapGAppsHook3
      ];

      nativeCheckInputs = [
        writableTmpDirAsHomeHook
      ];

      buildInputs = [
        boost
        catch2_3
        cpp-jwt
        cubeb
        enet
        ffmpeg-headless
        fmt
        frozen-containers
        gamemode
        httplib
        kdePackages.quazip
        libopus
        libusb1
        lz4
        nlohmann_json
        oaknut
        openssl
        qt6.qtbase
        qt6.qtmultimedia
        qt6.qtwayland
        qt6.qtcharts
        qt6.qtimageformats
        qt6.qtwebengine
        sdl3
        simpleini
        sirit
        spirv-headers
        spirv-tools
        vulkan-headers
        vulkan-memory-allocator
        vulkan-utility-libraries
        xbyak
        zlib
      ];

      cmakeFlags = [
        # Use the packaged dependencies instead of downloading them with CPM.
        (lib.cmakeBool "CPMUTIL_FORCE_SYSTEM" true)

        # These are always built from source upstream, so point CPM at the
        # sources we already fetched instead of letting it hit the network.
        (lib.cmakeFeature "zstd_CUSTOM_DIR" "${zstdSrc}")
        (lib.cmakeBool "zbic_FORCE_BUNDLED" true)
        (lib.cmakeFeature "zbic_CUSTOM_DIR" "${zbicSrc}")
        (lib.cmakeBool "xxhash_FORCE_BUNDLED" true)
        (lib.cmakeFeature "xxhash_CUSTOM_DIR" "${xxhash.src}")
        (lib.cmakeBool "reshade_FORCE_BUNDLED" true)
        (lib.cmakeFeature "reshade_CUSTOM_DIR" "${reshadeSrc}")
        (lib.cmakeBool "xz_FORCE_BUNDLED" true)
        (lib.cmakeFeature "xz_CUSTOM_DIR" "${xzSrc}")
        (lib.cmakeBool "LibArchive_FORCE_BUNDLED" true)
        (lib.cmakeFeature "LibArchive_CUSTOM_DIR" "${libarchiveSrc}")

        (lib.cmakeFeature "LICHII_TZDB_PATH" "${tzdbSrc}")
        (lib.cmakeFeature "LICHII_NXFORMAT_ROOT" "${nxformat}")

        # Optional features
        # Upstream's tree is not warning-clean under this clang version (e.g.
        # -Wshadow), and a warning-as-error would break the build on every bump.
        (lib.cmakeBool "ENABLE_WERROR" false)
        (lib.cmakeBool "LICHII_USE_QT_WEB_ENGINE" true)
        (lib.cmakeBool "LICHII_USE_QT_MULTIMEDIA" true)
        (lib.cmakeBool "LICHII_INSTALL_UDEV_RULES" true)
      ]
      ++ lib.optionals withPgo [
        # Same flags as upstream's Linux PGO release job. The profile ships in the
        # source tree (eglantine.profdata).
        (lib.cmakeFeature "CMAKE_C_FLAGS" "-fprofile-use=${finalAttrs.src}/eglantine.profdata -Wno-backend-plugin -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date")
        (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-fprofile-use=${finalAttrs.src}/eglantine.profdata -Wno-backend-plugin -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date")
      ];

      qtWrapperArgs = [
        "--prefix"
        "LD_LIBRARY_PATH"
        ":"
        "${placeholder "out"}/lib/lichii"
        "--prefix"
        "LD_LIBRARY_PATH"
        ":"
        (lib.makeLibraryPath [
          pipewire
          vulkan-loader
        ])
      ];

      passthru = {
        inherit nxformat;
      };

      meta = {
        description = "Experimental Nintendo Switch 2 emulator derived from Eden and yuzu";
        homepage = "https://github.com/zortos293/Lichii";
        downloadPage = "https://github.com/zortos293/Lichii/releases";
        license = lib.licenses.gpl3Plus;
        mainProgram = "lichii";
        maintainers = [ lib.maintainers.gigamonster256 ];
        platforms = [
          "x86_64-linux"
          "aarch64-linux"
        ];
      };
    });
}
