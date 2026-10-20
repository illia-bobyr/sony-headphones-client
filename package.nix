# Based on pkgs/by-name/so/sony-headphones-client/package.nix in nixpkgs, but
# building mos9527's actively maintained fork (the successor of Plutoberth's
# archived client), which supports newer devices such as the WH-1000XM5.
{
  lib,
  stdenv,
  fetchFromGitHub,
  applyPatches,
  cmake,
  pkg-config,
  git,
  makeWrapper,
  bluez,
  dbus,
  fontconfig,
  systemdLibs,
  libGL,
  libxkbcommon,
  wayland,
  wayland-scanner,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxscrnsaver,
  makeDesktopItem,
  copyDesktopItems,
}:

let
  # The upstream build fetches these with CMake FetchContent, which cannot
  # work in the sandbox. The versions must match contrib/CMakeLists.txt.
  fmt = fetchFromGitHub {
    owner = "fmtlib";
    repo = "fmt";
    tag = "12.1.0";
    hash = "sha256-ZmI1Dv0ZabPlxa02OpERI47jp7zFfjpeWCy1WyuPYZ0=";
  };
  imgui = fetchFromGitHub {
    owner = "ocornut";
    repo = "imgui";
    tag = "v1.92.7";
    hash = "sha256-wHJliNAMMLpfy2R3weHIPOtaJiZMPxk2S/n7uJPLvzM=";
  };
  sdl3 = applyPatches {
    src = fetchFromGitHub {
      owner = "libsdl-org";
      repo = "SDL";
      tag = "release-3.2.26";
      hash = "sha256-edcub/zeho4mB3tItp+PSD5l+H6jUPm3seiBP6ppT0k=";
    };
    # FetchContent skips PATCH_COMMAND for pre-populated sources, so apply it here.
    # Copy of contrib/SDL-disable-dynapi.patch from the pinned source; refresh on bumps.
    patches = [ ./SDL-disable-dynapi.patch ];
  };

  # SDL3 is statically linked and loads these through dlopen() at run time.
  runtimeLibs = [
    libGL
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxext
    libxfixes
    libxi
    libxrandr
    libxscrnsaver
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "SonyHeadphonesClient";
  # No releases or tags exist for this line yet, so pin a commit of the default branch.
  version = "2.0.0-unstable-2026-10-20";

  src = fetchFromGitHub {
    owner = "mos9527";
    repo = "SonyHeadphonesClient";
    rev = "8f4808cb635f5a176df0b7b5aea959818be5129e";
    hash = "sha256-kEhTxLEMCUmA9gfJlZgdN8PETmoAZaRzYeUIupaXiI8=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    git
    makeWrapper
    wayland-scanner
    copyDesktopItems
  ];

  buildInputs = [
    bluez
    dbus
    fontconfig
    systemdLibs
  ]
  ++ runtimeLibs;

  cmakeFlags = [
    "-DFETCHCONTENT_FULLY_DISCONNECTED=ON"
    "-DFETCHCONTENT_SOURCE_DIR_FMT=${fmt}"
    "-DFETCHCONTENT_SOURCE_DIR_IMGUI=${imgui}"
    "-DFETCHCONTENT_SOURCE_DIR_SDL3=${sdl3}"
    "-DMDR_BUILD_TESTING=OFF"
    "-DMDR_GIT_COMMIT_HASH=${builtins.substring 0 7 finalAttrs.src.rev}"
    "-DMDR_GIT_BRANCH_NAME=v1-compat"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin client/SonyHeadphonesClient
    wrapProgram $out/bin/SonyHeadphonesClient \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "SonyHeadphonesClient";
      exec = "SonyHeadphonesClient";
      desktopName = "Sony Headphones Client";
      comment = "A client recreating the functionality of the Sony Headphones app";
      categories = [
        "Audio"
        "Mixer"
      ];
    })
  ];

  meta = {
    description = "Client recreating the functionality of the Sony Headphones app";
    homepage = "https://github.com/mos9527/SonyHeadphonesClient";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "SonyHeadphonesClient";
  };
})
