{
  pkgs,
  lib,
  ...
}: let
  version = "1.4.6";

  # Hashes from https://teamwork-graph.atlassian.com/cli/SHA256SUMS-v<version>
  assets = {
    x86_64-linux = {
      name = "linux-x64";
      hash = "sha256:289e804ffae54fe958d0be3ea8374dc806a7e341d3cf34e5feca81ad0c1f41bf";
    };
    aarch64-darwin = {
      name = "darwin-arm64";
      hash = "sha256:e95b9285a97f3d79a4ae1122264a43f72522740944de2dc8ff1b92376418926d";
    };
  };
  asset = assets.${pkgs.stdenv.hostPlatform.system};

  # Bun single-file executable: stripping drops the embedded JS payload.
  twg = pkgs.stdenvNoCC.mkDerivation {
    pname = "twg";
    inherit version;
    src = pkgs.fetchurl {
      url = "https://teamwork-graph.atlassian.com/cli/twg-${asset.name}-v${version}";
      inherit (asset) hash;
    };
    dontUnpack = true;
    dontStrip = true;
    nativeBuildInputs = lib.optionals pkgs.stdenv.isLinux [pkgs.autoPatchelfHook];
    buildInputs = lib.optionals pkgs.stdenv.isLinux [pkgs.stdenv.cc.cc.lib];
    installPhase = ''
      install -Dm755 $src $out/bin/twg
    '';
    meta = {
      description = "Atlassian Teamwork Graph CLI";
      homepage = "https://developer.atlassian.com/cloud/twg-cli/";
      license = lib.licenses.unfree;
      mainProgram = "twg";
      platforms = builtins.attrNames assets;
    };
  };
in {
  home.packages = [twg];
}
