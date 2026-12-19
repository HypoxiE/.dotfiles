{host, ...}: {
  networking.hostName = host;
  networking = {
    resolvconf.dnsExtensionMechanism = false;
    nameservers = ["127.0.0.1:5300"];
    wireless.iwd = {
      enable = true;

      settings = {
        General = {
          EnableNetworkConfiguration = true;
        };

        Station = {
          PowerSave = false;
        };
      };
    };
  };

  networking.bridges.whonix-br.interfaces = [];
  networking.interfaces.whonix-br.useDHCP = false;
  networking.firewall.interfaces.whonix-br.allowedTCPPorts = [];
  networking.firewall.interfaces.whonix-br.allowedUDPPorts = [];

  networking.proxy = {
    # default = "socks5h://10.245.48.119:65000";
    # httpProxy = "http://10.245.48.119:65001";
    # httpsProxy = "http://10.245.48.119:65001";
    # default = "socks5://127.0.0.1:10800";
    # httpProxy = "http://127.0.0.1:10800";
    # httpsProxy = "http://127.0.0.1:10800";
    # noProxy = "127.0.0.1,localhost,internal.domain";
  };
}
