{pkgs, ...}: let
  other-pkgs = import ./build_pksg.nix {inherit pkgs;};
in {
  gtk = {
    enable = true;
    cursorTheme = {
      name = "Hatsune Miku";
      package = other-pkgs.input.miku-cursor;
      size = 24;
    };
    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "Tela";
    };

    theme = {
      package = pkgs.orchis-theme;
      name = "Orchis-Dark";
    };
    colorScheme = "dark";
    gtk2.extraConfig = ''
      gtk-cursor-theme-size = 12
      gtk-cursor-theme-name = "capitaine-cursors"
    '';
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-cursor-theme-size = 12;
      gtk-cursor-theme-name = "capitaine-cursors";
    };
    gtk4.extraConfig = {
      Settings = ''
        gtk-application-prefer-dark-theme=1
      '';
    };
  };
}
