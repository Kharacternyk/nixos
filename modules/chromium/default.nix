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
  environment.systemPackages = [
    qbiumPackages.desktopItem
    qbiumPackages.launcher
    (profiles.chromiumProfile "citron")
    (profiles.chromiumProfile "green")
    (profiles.chromiumProfile "apricot")
  ];
  programs.chromium = {
    defaultSearchProviderEnabled = true;
    defaultSearchProviderSearchURL = "${searchUrl}{searchTerms}";
    enable = true;
    extraOpts = import ./policies.nix;
    initialPrefs = import ./initial-preferences.nix;
  };
}
