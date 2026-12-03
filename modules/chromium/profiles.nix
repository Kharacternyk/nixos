{
  bubblewrap,
  chromium,
  lib,
  writeShellScriptBin,
  writeTextDir,
}:
rec {
  chromiumProfile =
    name: color:
    writeShellScriptBin name ''
      exec ${withTheme color} -- ${lib.getExe chromium} \
        --user-data-dir="''${XDG_CONFIG_HOME:-$HOME/.config}/${name}" \
        --new-window "$@"
    '';
  policyDir = "chromium/policies/managed";
  withTheme =
    color:
    let
      policy = lib.pipe color [
        (color: {
          BrowserThemeColor = color;
        })
        builtins.toJSON
        (writeTextDir "20-theme.json")
      ];
    in
    lib.concatStringsSep " " [
      "${lib.getExe bubblewrap} --dev-bind / /"
      "--overlay-src /etc/${policyDir}"
      "--overlay-src ${policy}"
      "--ro-overlay /etc/${policyDir}"
    ];
}
