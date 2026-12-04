{
  bubblewrap,
  chromium,
  lib,
  writeShellScriptBin,
  writeTextDir,
}:
let
  themes = import ./themes.nix;
in
rec {
  chromiumProfile =
    theme:
    writeShellScriptBin "chromium-${theme}" ''
      exec ${withTheme theme} -- ${lib.getExe chromium} \
        --user-data-dir="''${XDG_CONFIG_HOME:-$HOME/.config}/chromium-${theme}" \
        --new-window "$@"
    '';
  withTheme =
    theme:
    let
      policy = lib.pipe themes.${theme}.color [
        (color: {
          BrowserThemeColor = color;
        })
        builtins.toJSON
        (writeTextDir "policies/managed/20-theme.json")
      ];
      preferences = lib.pipe themes.${theme}.variant [
        (import ./initial-preferences.nix)
        builtins.toJSON
        (writeTextDir "initial_preferences")
      ];
    in
    lib.concatStringsSep " " [
      "${lib.getExe bubblewrap} --dev-bind / /"
      "--overlay-src /etc/chromium"
      "--overlay-src ${policy}"
      "--overlay-src ${preferences}"
      "--ro-overlay /etc/chromium"
    ];
}
