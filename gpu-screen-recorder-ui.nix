{
  src,
  pkgs ? import <nixpkgs> { },
  lib,
  pkg-config,
  addDriverRunpath,
  desktop-file-utils,
  makeWrapper,
  meson,
  ninja,
  cmake,
  libpulseaudio,
  libdrm,
  mesa,
  gpu-screen-recorder,
  libglvnd,
  libX11,
  libXrandr,
  libXcomposite,
  libXcursor,
  libXext,
  libXfixes,
  libXrender,
  libXi,
  libcap,
  freetype,
  glib,
  pango,
  gpu-screen-recorder-notification,
  dbus,
  wayland,
  wayland-scanner,
  wrapGAppsHook3,
  libxkbcommon,
  gsettings-desktop-schemas,
  libva,
  ffmpeg,
  wrapperDir ? "/run/wrappers/bin",
}:
pkgs.stdenv.mkDerivation (finalAttrs: {
  name = "gpu-screen-recorder-ui";
  version = "1.13.10";

  inherit src;

  # gsr-global-hotkeys is the source of a setcap security wrapper in module.nix.
  # wrapGAppsHook3 would turn it (and every other executable in $out/bin) into a
  # bash script, which NixOS now rejects (ensure-wrapper-integrity requires ELF
  # sources). Wrap only gsr-ui explicitly below instead.
  dontWrapGApps = true;

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
    makeWrapper
    meson
    cmake
    ninja
  ];

  buildInputs = [
    gsettings-desktop-schemas
    libxkbcommon
    freetype
    glib
    pango
    libpulseaudio
    desktop-file-utils
    libdrm
    libX11
    libXrandr
    libXcomposite
    libXcursor
    libXext
    libXfixes
    libXrender
    libXi
    wayland
    dbus
    wayland-scanner
    libcap
    libva
    ffmpeg
  ];

  preFixup =
    let
      gpu-screen-recorder-wrapped = gpu-screen-recorder.override {
        inherit wrapperDir;
      };
    in
    ''
      # wrapGApp = wrapProgram + the hook's gappsWrapperArgs (GSettings/GIO env).
      # dontWrapGApps disables the hook's blanket wrapping but still populates
      # gappsWrapperArgs, so gsr-ui keeps the env without wrapping other binaries.
      wrapGApp "$out/bin/gsr-ui" \
        --prefix PATH : ${wrapperDir} \
        --suffix PATH : ${
          lib.makeBinPath [
            gpu-screen-recorder-notification
            gpu-screen-recorder-wrapped
            pkgs.bash
          ]
        }:"$out/bin" \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            mesa
            libglvnd
            addDriverRunpath.driverLink
          ]
        }
    '';

  meta = {
    description = "Shadowplay-like frontend for gpu-screen-recorder.";
    homepage = "https://git.dec05eba.com/gpu-screen-recorder-ui/about/";
    license = lib.licenses.gpl3Only;
    mainProgram = "gpu-screen-recorder-ui";
    maintainers = with lib.maintainers; [
      {
        email = "enovale@proton.me";
        name = "enova";
      }
      {
        email = "iwisp360@protonmail.com";
        name = "iWisp360";
      }
      {
        email = "rPlakama@proton.me";
        name = "rPlakama";
      }
    ];
    platforms = [ "x86_64-linux" ];
  };
})
