{
  pkgs,
  config,
  ...
}: let
  proton-gw = pkgs.fetchurl {
    url = "https://dawn.wine/dawn-winery/dwproton/releases/download/dwproton-11.0-2/dwproton-11.0-2-x86_64.tar.xz";
    sha256 = "sha256-h8agHudNEYccm55l2M2TN6YvRvQHEqnEdj+NVxUXlds=";
  };
  proton-ge = pkgs.fetchurl {
    url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton10-34/GE-Proton10-34.tar.gz";
    sha256 = "sha256-UcWAtmqDPHOZj+APBxfurFcZdlQECi8u1RiePuaNdz0=";
  };
in {
  home.packages = with pkgs; [
    steam
    protonup-qt
    prismlauncher
  ];

  home.activation.installProtonGWGE = config.lib.dag.entryAfter ["writeBoundary"] ''
    export PATH=${pkgs.lib.makeBinPath [pkgs.gnutar pkgs.gzip pkgs.xz]}:$PATH

    mkdir -p $HOME/.steam/root/compatibilitytools.d
    tar -xvJf ${proton-gw} -C $HOME/.steam/root/compatibilitytools.d
    tar -xvf ${proton-ge} -C $HOME/.steam/root/compatibilitytools.d
  '';
}
