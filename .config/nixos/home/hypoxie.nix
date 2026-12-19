{
  config,
  pkgs,
  ...
}: let
  my-pkgs = import ./build_my_pksg.nix {inherit pkgs;};
  other-pkgs = import ./build_pksg.nix {inherit pkgs;};
in {
  imports = [
    ../../hypr/hyprland.nix

    ./fastfetch.nix

    ./remote-volumes/yandex.nix

    ./ssh.nix
    ./emacs.nix

    ./browsers/zen-browser.nix
    ./browsers/firefox.nix

    ./autoclicker.nix

    ./spicetify.nix

    ./gtk.nix

    ./games.nix
  ];

  home.username = "hypoxie";
  home.homeDirectory = "/home/hypoxie";

  home.stateVersion = "26.05";

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;

    age.keyFile = "${config.home.homeDirectory}/passwords-sync/sops-key";
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "HypoxiE";
        email = "kosmaer42@gmail.com";
      };
      init.defaultBranch = "main";
      credential.helper = "store";
      credential.useHttpPath = false;
    };
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      obs-multi-rtmp
    ];
  };

  programs.zsh = {
    enable = true;
    shellAliases = {
      img = "chafa";
    };
  };

  home.sessionVariables = {
    XCURSOR_THEME = "Hatsune Miku";
    XCURSOR_SIZE = "24";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = ["zen-beta.desktop"];
      "application/xhtml+xml" = ["zen-beta.desktop"];
      "x-scheme-handler/http" = ["zen-beta.desktop"];
      "x-scheme-handler/https" = ["zen-beta.desktop"];
      "application/pdf" = ["zen-beta.desktop"];
      "text/plain" = ["emacsclient.desktop"];
    };
  };
  xdg.configFile."udiskie/config.yml".text = ''
    mount_options:
      - options: sync
    device_config:
      - id_uuid: "4d175447-f05f-47b8-9453-e67685571393"
        ignore: true
  '';

  home.packages = with pkgs; [
    (import ./python.nix {inherit pkgs;})

    other-pkgs.input.miku-cursor
    other-pkgs.input.catgirl-downloader

    nixos-generators
    deploy-rs
    nixos-anywhere

    my-pkgs.input.go-colors-picker
    my-pkgs.input.screenland
    my-pkgs.input.wallpaper-manager

    chafa
    jq # for system monitor
    ncdu # disk analiser
    dnsutils # dig
    qrencode # qr codes
    ffmpeg
    zip
    p7zip
    kdePackages.dolphin # file manager
    keepassxc # password manager
    unzip
    calc
    libreoffice
    gimp
    krita
    cups
    pantum-driver # принтеры
    zathura #pdf viewer
    virt-manager
    virt-viewer
    qemu

    #wayland
    grim
    wl-clipboard
    wl-clip-persist
    cliphist
    hyprland
    hyprlock
    hyprpicker
    eww
    awww
    wayland
    wayland-protocols
    kitty
    fuzzel
    swaynotificationcenter
    libnotify
    remmina # Для подключения к виртуалке винды

    #communication
    ayugram-desktop
    legcord

    #keyboard
    qmk
    usbutils
    via
    keychron-udev-rules
    lan-mouse

    #programming
    texlive.combined.scheme-full
    arduino
    rustc
    rust-analyzer
    cargo
    openscad
    android-tools
    mtkclient
    bruno # http requests
    # gcc
    gdb
    cmake
    fmt
    ninja
    alejandra
    nixd
    ansible
    jdk
    typst
    tinymist
    gopls
    go

    blender
    godot_4
    pkg-config
    clang
    llvm

    #vtubing
    inochi-session
    inochi-creator
    openseeface
  ];
}
