# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{pkgs, ...}: let
  scriptsDir = ../../../scripts;
  scripts = builtins.attrNames (builtins.readDir scriptsDir);
in {
  nix.settings = {
    keep-outputs = true;
    keep-derivations = true;
  };
  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.trusted-users = ["root" "hypoxie"];

  boot.binfmt.emulatedSystems = [
    "aarch64-linux"
  ];

  environment.etc = builtins.listToAttrs (map (name: {
      name = name;
      value = {
        source = "${scriptsDir}/${name}";
      };
    })
    scripts);

  #Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = false;
  #boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.systemd.enable = true;
  powerManagement.enable = true;

  boot.tmp.useTmpfs = true;
  boot.tmp.zramSettings.zram-size = "min(ram / 2, 512)";

  systemd.tmpfiles.rules = [
    "d /swap 0755 root root -"
  ];

  imports = [
    ./grub.nix

    ./power-management.nix

    ./shells/zsh.nix
    ./shells/bash.nix

    ./networking/v2raya.nix
    ./networking/dns.nix
    ./networking/nftables.nix
    ./networking/networking.nix
    ./networking/caching-server.nix

    ./code-editors/emacs.nix

    ./specific/specific-hynix.nix
    ./specific/specific-laptop.nix
  ];

  services.flatpak.enable = true;

  boot.kernel.sysctl = {
    "net.ipv6.conf.whonix-br.disable_ipv6" = 1;
    "net.bridge.bridge-nf-call-iptables" = 0;
    "net.bridge.bridge-nf-call-ip6tables" = 0;
  };

  # Set your time zone.
  time.timeZone = "Europe/Moscow";
  # time.timeZone = "Asia/Jakarta";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.supportedLocales = ["ru_RU.UTF-8/UTF-8" "en_US.UTF-8/UTF-8"];

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  services.printing = {
    enable = true;
    drivers = [pkgs.pantum-driver];
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  users.users.hypoxie = {
    isNormalUser = true;
    shell = pkgs.zsh;
    home = "/home/hypoxie";
    uid = 1000;
    extraGroups = ["libvirtd" "kvm" "wheel" "video" "input" "networkmanager" "dialout" "uucp" "wireshark" "shared" "davfs2" "docker"];
    hashedPassword = "$y$j9T$V5rb1BaLPo0d1DX.EUT6L/$abkQaBz3UvM9f9siqN0eKApxlMqfThyY1YRklHGeokA";
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="0860", MODE="0666"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="d030", MODE="0666"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="d038", MODE="0666"
  '';
  services.udisks2.enable = true;
  hardware.uinput.enable = true;

  programs.bash.enable = false;
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;
  programs.steam.enable = true;
  programs.xwayland.enable = true;
  # programs.starship.enable = true;
  # programs.zoxide.enable = true;
  # programs.home-manager.enable = true;

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  environment.systemPackages = with pkgs; [
    qemu
    qemu-user
    pkg-config

    rclone
    sops
    age

    socat
    gnumake
    adwaita-icon-theme
    pulseaudio # регулировка звука
    playerctl # управление музыкой
    brightnessctl
    ddcutil # яркость

    yazi
    tree
    htop
    iwd # wifi
    bluez # bluetooth
    wget # для web запросов
    gtk3 # Необходимо для запуска gui приложений
    wev # Для получения кейкодов клавиш
    fastfetch
    git
    zoxide
    fzf # для поиска

    go
    python3
    gcc

    stow
    OVMF
    virtiofsd
    udiskie
    mangohud
    qbittorrent

    rsync

    xorriso #for iso generate
    tcpdump
  ];

  fonts.packages = with pkgs; [
    material-symbols
    liberation_ttf
  ];

  services.syncthing = {
    enable = true;
    user = "hypoxie";
    dataDir = "/home/hypoxie";
    configDir = "/home/hypoxie/.config/syncthing";
  };

  environment.sessionVariables = {
    PATH = "$HOME/.local/bin:$PATH";

    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.docker.autoPrune.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu.vhostUserPackages = with pkgs; [
      virtiofsd
    ];
  };

  system.stateVersion = "26.05"; # Did you read the comment?
}
