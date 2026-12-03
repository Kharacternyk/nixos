{
  host,
  lib,
  pkgs,
  qbium,
  ublock-origin-lite,
  ...
}:
let
  searchUrl = "https://unduck.link/?q=";
  profiles = pkgs.callPackage ./profiles.nix { };
  qbiumPackages = pkgs.callPackage ./qbium.nix {
    inherit qbium searchUrl ublock-origin-lite;
    inherit (profiles) withTheme;
  };
in
lib.optionalAttrs (host ? hasScreen) {
  environment = {
    etc."${profiles.policyDir}/10-theme.json".text = builtins.toJSON {
      BrowserThemeColor = "#FFDB68";
    };
    systemPackages = [
      qbiumPackages.desktopItem
      qbiumPackages.launcher
      pkgs.chromium
      (profiles.chromiumProfile "chromium-green" "#A5DA17")
      (profiles.chromiumProfile "chromium-terracotta" "#CF7258")
    ];
  };
  programs.chromium = {
    defaultSearchProviderEnabled = true;
    defaultSearchProviderSearchURL = "${searchUrl}{searchTerms}";
    enable = true;
    extraOpts = import ./policies.nix;
    initialPrefs = import ./initial-preferences.nix;
  };
}
