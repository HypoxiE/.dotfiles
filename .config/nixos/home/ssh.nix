{
  config,
  pkgs,
  ...
}: {
  home.packages = with pkgs; [
    gnupg
  ];
  sops = {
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
        Port = 55590;
        IdentityFile = "~/.ssh/keys/ru_vpn_server";
      };
      "s_d" = {
        Port = 55590;
        IdentityFile = "~/.ssh/keys/secret_deployments_key";
      };
      "nash_server" = {
        Port = 18447;
        IdentityFile = "~/.ssh/keys/nash_server";
      };

      # Local devices
      "raspberry" = {
      };
      "phone_realme" = {
        User = "u0_a269";
        Port = 8022;
      };
      "andrew_raspberry" = {
        Port = 22;
        IdentityFile = "~/.ssh/keys/andrew_raspberry";
      };
    };
  };
}
