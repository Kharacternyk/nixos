{
  chromium,
  lib,
  pkgs,
  qbium,
  searchUrl,
  ublock-origin-lite,
  withTheme,
}:
let
  browserConfig = {
    inherit pkgs searchUrl;
    hintKeys = "asdfghjkl";
    scrollStep = 80;
    startPage = "https://wortschatz.link";
  };
  qbium' = qbium.lib.mkQbium browserConfig;
  ublock = pkgs.callPackage ./ublock-origin-lite.nix {
    src = ublock-origin-lite;
  };
in
rec {
  desktopItem = pkgs.makeDesktopItem {
    desktopName = "Qbium";
    exec = "${lib.getExe launcher} %u";
    mimeTypes = [
      "x-scheme-handler/http"
      "x-scheme-handler/https"
    ];
    name = "qbium";
  };
  launcher = pkgs.writeShellScriptBin "qbium" ''
    profile="''${XDG_CONFIG_HOME:-$HOME/.config}/chromium-keyboard"

    if [ "$#" -eq 0 ]; then
      set -- ${lib.escapeShellArg browserConfig.startPage}
    fi
    case "$1" in
      http://*|https://*) ;;
      *) exit 1 ;;
    esac

    exec ${withTheme "#CFC9CD"} \
      --tmpfs ${ublock}/_metadata \
      -- ${lib.getExe chromium} \
      --user-data-dir="$profile" \
      --load-extension=${qbium'},${ublock} \
      --new-window "$1"
  '';
}
