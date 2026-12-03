{
  lib,
  config,
  pkgs,
  spicetify-nix,
  #host,
  ...
}: let
  spicetify = spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  my-pkgs = import ./build_my_pksg.nix {inherit pkgs;};
  other-pkgs = import ./build_pksg.nix {inherit pkgs;};
  proton-gw = pkgs.fetchurl {
    url = "https://dawn.wine/dawn-winery/dwproton/releases/download/dwproton-11.0-2/dwproton-11.0-2-x86_64.tar.xz";
    sha256 = "sha256-h8agHudNEYccm55l2M2TN6YvRvQHEqnEdj+NVxUXlds=";
  };
  proton-ge = pkgs.fetchurl {
    url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/GE-Proton10-34/GE-Proton10-34.tar.gz";
    sha256 = "sha256-UcWAtmqDPHOZj+APBxfurFcZdlQECi8u1RiePuaNdz0=";
  };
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
  imports = [
    ../../hypr/hyprland.nix
  ];

  home.username = "hypoxie";
  home.homeDirectory = "/home/hypoxie";

  home.stateVersion = "26.05";

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;

    age.keyFile = "${config.home.homeDirectory}/passwords-sync/sops-key";

    secrets."yandex/username" = {};
    secrets."yandex/password" = {};
    secrets."yandex/encryption_password" = {};
    secrets."yandex/encryption_password_names" = {};

    templates."rclone.conf" = {
      content = ''
        [yandex]
        type = webdav
        url = https://webdav.yandex.ru
        vendor = other
        user = ${config.sops.placeholder."yandex/username"}
        pass = ${config.sops.placeholder."yandex/password"}

        [yandex-crypt]
        type = crypt
        remote = yandex:encrypted
        password = ${config.sops.placeholder."yandex/encryption_password"}
        password2 = ${config.sops.placeholder."yandex/encryption_password_names"}
      '';

      mode = "0600";
    };

    secrets."servers_ip_addresses/ru_vpn" = {};
    secrets."servers_ip_addresses/s_d" = {};
    secrets."servers_ip_addresses/nash_server" = {};
    secrets."servers_ip_addresses/raspberry" = {};
    secrets."servers_ip_addresses/phone_realme" = {};
    secrets."servers_ip_addresses/andrew_raspberry" = {};

    templates."ssh-hosts".content = ''
      Host ru_vpn
        HostName ${config.sops.placeholder."servers_ip_addresses/ru_vpn"}

      Host s_d
        HostName ${config.sops.placeholder."servers_ip_addresses/s_d"}

      Host nash_server
        HostName ${config.sops.placeholder."servers_ip_addresses/nash_server"}

      Host raspberry
        HostName ${config.sops.placeholder."servers_ip_addresses/raspberry"}

      Host phone_realme
        HostName ${config.sops.placeholder."servers_ip_addresses/phone_realme"}

      Host andrew_raspberry
        HostName ${config.sops.placeholder."servers_ip_addresses/andrew_raspberry"}
    '';
  };

  systemd.user.services.rclone-yandex = {
    Unit = {
      Description = "Encrypted Yandex Disk";
      After = ["sops-nix.service" "network-online.target"];
      Wants = ["network-online.target"];
    };

    Service = {
      Type = "simple";

      ExecStartPre = [
        "${pkgs.coreutils}/bin/mkdir -p %h/yandex"

        "${pkgs.rclone}/bin/rclone mkdir yandex:encrypted --config ${config.sops.templates."rclone.conf".path}"
      ];

      ExecStart = ''
        ${pkgs.rclone}/bin/rclone mount \
          --config ${config.sops.templates."rclone.conf".path} \
          yandex-crypt: \
          %h/yandex \
          --vfs-cache-mode writes \
          --log-level INFO \
          --log-file /tmp/rclone-yandex.log
      '';

      ExecStop = "${pkgs.util-linux}/bin/umount %h/yandex";

      Restart = "on-failure";
      RestartSec = 5;
    };

    Install = {
      WantedBy = ["default.target"];
    };
  };

  home.activation.installProtonGWGE = config.lib.dag.entryAfter ["writeBoundary"] ''
    export PATH=${pkgs.lib.makeBinPath [pkgs.gnutar pkgs.gzip pkgs.xz]}:$PATH

    mkdir -p $HOME/.steam/root/compatibilitytools.d
    tar -xvJf ${proton-gw} -C $HOME/.steam/root/compatibilitytools.d
    tar -xvf ${proton-ge} -C $HOME/.steam/root/compatibilitytools.d
  '';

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

  programs.spicetify = {
    enable = true;
    #theme = spicePkgs.themes.catppuccin;
    enabledExtensions = with spicetify.extensions; [
      adblock
      hidePodcasts
    ];
  };

  programs.zen-browser = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisableFirefoxAccounts = true;
      DisableAccounts = true;
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;

      Preferences = {
        "browser.tabs.closeWindowWithLastTab" = {
          Value = false;
          Status = "locked";
        };
        "browser.newtabpage.activity-stream.default.sites" = {
          Value = "";
          Status = "locked";
        };
        "browser.startup.page" = {
          Value = 3;
          Status = "locked";
        };
        "browser.aboutwelcome.enabled" = {
          Value = false;
          Status = "locked";
        };
        "zen.welcome-screen.seen" = {
          Value = true;
          Status = "locked";
        };
        "zen.welcome-screen.completed" = {
          Value = true;
          Status = "locked";
        };
        "zen.welcome-screen.enabled" = {
          Value = false;
          Status = "locked";
        };
      };
      ExtensionSettings = {
        "*".installation_mode = "blocked";
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "simple-translate@sienori" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-translate/latest.xpi";
          installation_mode = "force_installed";
        };
        "jid0-bnmfwWw2w2w4e4edvcdDbnMhdVg@jetpack" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tab-reloader/latest.xpi";
          installation_mode = "force_installed";
        };
        "keepassxc-browser@keepassxc.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
          installation_mode = "force_installed";
        };
        "webextension@metamask.io" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ether-metamask/latest.xpi";
          installation_mode = "force_installed";
        };
      };
      Permissions = {
        Camera = {
          Default = "block";
        };

        Microphone = {
          Default = "block";
        };

        Notifications = {
          Default = "block";
        };

        Location = {
          Default = "block";
        };
      };
    };
    profiles = {
      default = {
        isDefault = true;
        id = 0;
        name = "default";

        settings = {
          "zen.view.compact.enable" = true;
        };
        containersForce = true;
        containers = {
          Personal = {
            id = 1;
            color = "green";
            icon = "fingerprint";
          };
          University = {
            id = 2;
            color = "blue";
            icon = "briefcase";
          };
        };
        spaces = {
          Personal = {
            id = "1";
            container = 1;
          };

          University = {
            id = "2";
            container = 2;
          };
        };
      };
    };
    nativeMessagingHosts = [
      pkgs.keepassxc
    ];
  };

  programs.firefox = {
    enable = true;

    policies = {
      DisableTelemetry = true;
      DisableFirefoxAccounts = true;
      DisableAccounts = true;
      PasswordManagerEnabled = false;
      OfferToSaveLogins = false;

      Preferences = {
        "browser.tabs.closeWindowWithLastTab" = {
          Value = false;
          Status = "locked";
        };
        "browser.newtabpage.activity-stream.default.sites" = {
          Value = "";
          Status = "locked";
        };
        "browser.startup.page" = {
          Value = 3;
          Status = "locked";
        };
      };

      ExtensionSettings = {
        "*".installation_mode = "blocked";
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "simple-tab-groups@drive4ik" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-tab-groups/latest.xpi";
          installation_mode = "force_installed";
        };
        "simple-translate@sienori" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/simple-translate/latest.xpi";
          installation_mode = "force_installed";
        };
        "jid0-bnmfwWw2w2w4e4edvcdDbnMhdVg@jetpack" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tab-reloader/latest.xpi";
          installation_mode = "force_installed";
        };
        "keepassxc-browser@keepassxc.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser/latest.xpi";
          installation_mode = "force_installed";
        };
        "webextension@metamask.io" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ether-metamask/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };
    profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;
    };
    nativeMessagingHosts = [
      pkgs.keepassxc
    ];
  };

  programs.zsh = {
    enable = true;
    shellAliases = {
      img = "chafa";
      hevel = "swc-launch hevel";
    };
  };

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

  services.emacs = {
    enable = true;
    client.enable = true;
  };
  programs.emacs = {
    enable = true;
    extraPackages = epkgs: [
      epkgs.doom-themes
      epkgs.use-package
      epkgs.editorconfig
      epkgs.orderless
      epkgs.vertico
      epkgs.yaml-mode
      epkgs.consult
      epkgs.marginalia
      epkgs.corfu

      epkgs.rust-mode
      epkgs.cargo
      epkgs.toml-mode
      epkgs.treesit-auto

      epkgs.nix-mode
      epkgs.apheleia
      epkgs.lsp-mode
      epkgs.lsp-ui
      epkgs.nix-ts-mode

      epkgs.typst-ts-mode
      epkgs.websocket
      epkgs.typst-preview

      epkgs.go-mode
    ];
  };

  home.sessionVariables = {
    XCURSOR_THEME = "Hatsune Miku";
    XCURSOR_SIZE = "24";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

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

  systemd.user.services.ydotoold = {
    Unit = {
      Description = "ydotool daemon (user)";
    };

    Service = {
      ExecStart = "${pkgs.ydotool}/bin/ydotoold";
      Restart = "always";
      RestartSec = 1;
    };

    Install = {
      WantedBy = ["default.target"];
    };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    includes = [
      config.sops.templates."ssh-hosts".path
    ];

    settings = {
      "*" = {
        User = "hypoxie";
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";

        # Your settings
        SetEnv = {
          TERM = "xterm";
        };
      };

      # Global configs
      "ru_vpn" = {
        # HostName = "130.49.143.104";
        Port = 55590;
        IdentityFile = "~/.ssh/keys/ru_vpn_server";
      };
      "s_d" = {
        # HostName = "178.208.65.47";
        Port = 55590;
        IdentityFile = "~/.ssh/keys/secret_deployments_key";
      };
      "nash_server" = {
        # HostName = "192.168.0.162";
        Port = 22;
        IdentityFile = "~/.ssh/keys/nash_server";
      };

      # Local devices
      "raspberry" = {
        # HostName = "192.168.1.100";
      };
      "phone_realme" = {
        # HostName = "192.168.1.150";
        User = "u0_a269";
        Port = 8022;
      };
      "andrew_raspberry" = {
        # HostName = "192.168.0.112";
        Port = 22;
        IdentityFile = "~/.ssh/keys/andrew_raspberry";
      };
    };
  };

  home.packages = with pkgs; [
    (import ./python.nix {inherit pkgs;})

    other-pkgs.input.miku-cursor
    other-pkgs.input.catgirl-downloader
    hevel
    neuswc
    neuwld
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
    ydotool # автокликер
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

    #games
    steam
    protonup-qt
    prismlauncher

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

    #ssh
    gnupg
  ];
}
