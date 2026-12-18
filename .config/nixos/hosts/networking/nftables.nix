{...}: {
  # Open ports in the firewall.
  networking.firewall = {
    allowedTCPPorts = [
      22000 #syncthing
      10801 #tor socks proxy
      2017 #v2raya
      5081 #file caching server
      8000 #base opened
      22 #openssh
    ];
    allowedUDPPorts = [
      22000 #syncthing
      21027 #syncthing
      8000 # base opened
    ];
    checkReversePath = "loose";
    trustedInterfaces = ["virbr*" "Mihomo"];
  };

  networking.nftables = {
    enable = true;

    tables."dns-redirect" = {
      family = "inet";

      content = ''
        chain output {
          type nat hook output priority dstnat;
          policy accept;

          # Redirect all outgoing DNS requests to SmartDNS
          udp dport 53 counter redirect to :5300
          tcp dport 53 counter redirect to :5300
        }
      '';
    };
  };
}
