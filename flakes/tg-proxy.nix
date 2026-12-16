{ lib, stdenv, fetchurl }:

stdenv.mkDerivation rec {
    pname = "tg-proxy";
    version = "1.2.0";

    src = fetchurl {
        url = "https://github.com/AlexMelanFromRingo/tg-proxy/releases/download/v${version}/tg-proxy-linux-x86_64";
        hash = "sha256-ejMofeUrRlOa5p6Y2T/AVRaAToMIyEAYJfpeMazs6Vw=";
    };

    dontUnpack = true;
    installPhase = ''
        runHook preInstall
        install -Dm755 $src $out/bin/tg-proxy
        runHook postInstall
    '';
}
