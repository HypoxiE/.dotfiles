{pkgs, ...}: let
  fastfetchPatch = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/yunfachi/NixOwOS/master/overlays/fastfetch/create_nixowos_logo.patch";
    hash = "sha256-vk2utdrkiQRP20borVsKYZOiBvkRX2s3Ikdl0XyeXuA=";
  };

  fastfetchLogo =
    pkgs.runCommand "nixowos-fastfetch-logo.txt" {
      nativeBuildInputs = [pkgs.patch];
    } ''
      mkdir -p src/logo/ascii/n

      patch --batch --forward -p1 < ${fastfetchPatch} \
        || test -s src/logo/ascii/n/nixowos.txt

      cp src/logo/ascii/n/nixowos.txt "$out"
    '';
  fastfetchPackage = pkgs.writeShellScriptBin "fastfetch" ''
    if [ -n "''${KITTY_WINDOW_ID:-}" ] || [ "''${TERM:-}" = "xterm-kitty" ]; then
      exec ${pkgs.fastfetch}/bin/fastfetch \
        --logo-color-1 '#5277c3' \
        --logo-color-2 '#7ebae4' \
        --logo-color-3 '#df90af' \
        --logo-color-4 '#2d789e' \
        --logo-color-5 '#5f92d3' \
        "$@"
    else
      exec ${pkgs.fastfetch}/bin/fastfetch "$@"
    fi
  '';
in {
  programs.fastfetch = {
    enable = true;
    package = fastfetchPackage;

    settings = {
      logo = {
        type = "file";
        # type = "kitty";
        source = "${fastfetchLogo}";
      };
      modules = [
        "title"
        "separator"
        "os"
        "host"
        "kernel"
        "uptime"
        "shell"
        "display"
        "de"
        "wm"
        "wmtheme"
        "theme"
        "icons"
        "terminal"
        "terminalfont"
        "cpu"
        "gpu"
        "memory"
        "disk"
        "localip"
        "battery"
      ];
    };
  };
}
