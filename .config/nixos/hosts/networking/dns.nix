{lib, ...}: {
  services.smartdns = {
    enable = true;
    bindPort = 5300;

    settings = {
      bind = [
        "127.0.0.1:5300"
        "[::1]:5300"
      ];

      bind-tcp = [
        "127.0.0.1:5300"
        "[::1]:5300"
      ];

      cache-size = 4096;

      # Default upstream: Cloudflare DoH
      server-https = [
        "https://1.1.1.1/dns-query -host-name cloudflare-dns.com -http-host cloudflare-dns.com -tls-host-verify cloudflare-dns.com"

        "https://77.88.8.8/dns-query -host-name common.dot.dns.yandex.net -http-host common.dot.dns.yandex.net -tls-host-verify common.dot.dns.yandex.net -group yandex -exclude-default-group"
      ];

      # Domain-based routing
      nameserver = [
        "/ru/yandex"
        "/su/yandex"
      ];

      # log-level = "debug";
      # log-console = "yes";
    };
  };

  nixpkgs.overlays = [
    (final: prev: {
      smartdns = prev.smartdns.overrideAttrs (old: {
        version = "48.4";

        src = prev.fetchFromGitHub {
          owner = "pymumu";
          repo = "smartdns";
          rev = "Release48.4";
          hash = "sha256-q9xHDccu2WUwQl9nCbxdtNFLpq5ei7V8XIoRa7w5BpE=";
        };

        makeFlags =
          (lib.filter
            (flag: !(lib.hasPrefix "VER=" flag))
            old.makeFlags)
          ++ ["VER=48.4"];
      });
    })
  ];
}
