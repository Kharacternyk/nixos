{
  lib,
  manifest ? lib.importJSON "${src}/chromium/manifest.json" // {
    key = lib.fileContents ./ublock-origin-lite.pub;
  },
  src,
  stdenvNoCC,
  writeText,
}:
stdenvNoCC.mkDerivation {
  inherit (manifest) version;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/_metadata"
    cp -r . "$out/"
    runHook postInstall
  '';
  pname = "ublock-origin-lite";
  postPatch = lib.pipe manifest [
    builtins.toJSON
    (writeText "ublock-origin-lite-manifest.json")
    (manifest: "cp ${manifest} manifest.json")
  ];
  src = "${src}/chromium";
}
