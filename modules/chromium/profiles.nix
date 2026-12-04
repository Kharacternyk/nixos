{
  bubblewrap,
  chromium,
  lib,
  writeShellScriptBin,
  writeTextDir,
}:
let
  policyDir = "/etc/chromium/policies/managed";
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
      policy = lib.pipe themes.${theme} [
        (color: {
          BrowserThemeColor = color;
        })
        builtins.toJSON
        (writeTextDir "20-theme.json")
      ];
    in
    lib.concatStringsSep " " [
      "${lib.getExe bubblewrap} --dev-bind / /"
      "--overlay-src ${policyDir}"
      "--overlay-src ${policy}"
      "--ro-overlay ${policyDir}"
    ];
}
