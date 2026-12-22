{lib, ...}: {
  # services.smartdns = {
  #   enable = true;
  #   bindPort = 53;

  #   settings = {
  #     bind = [
  #       "127.0.0.1:53"
  #       "[::1]:53"
  #     ];

  #     bind-tcp = [
  #       "127.0.0.1:53"
  #       "[::1]:53"
  #     ];

  #     cache-size = 4096;

  #     # Default upstream: Cloudflare DoH
  #     server-https = [
  #       "https://1.1.1.1/dns-query -host-name cloudflare-dns.com -http-host cloudflare-dns.com -tls-host-verify cloudflare-dns.com"

  #       "https://77.88.8.8/dns-query -host-name common.dot.dns.yandex.net -http-host common.dot.dns.yandex.net -tls-host-verify common.dot.dns.yandex.net -group yandex -exclude-default-group"
  #     ];

  #     # Domain-based routing
  #     nameserver = [
  #       "/ru/yandex"
  #       "/su/yandex"
  #     ];

  #     log-level = "debug";
  #     log-console = "yes";
  #   };
  # };

  services.adguardhome = {
    enable = true;

    # Web interface
    host = "127.0.0.1";
    port = 3003;

    # Allow UI changes to persist.
    # Nix-declared settings still take precedence.
    mutableSettings = true;

    openFirewall = false;

    settings = {
      dns = {
        # Listen only on localhost.
        bind_hosts = ["127.0.0.1"];
        port = 5300;

        # Default upstream: Cloudflare.
        # .ru and .su: Yandex.
        upstream_dns = [
          "sdns://AgcAAAAAAAAABzEuMS4xLjEAEmNsb3VkZmxhcmUtZG5zLmNvbQovZG5zLXF1ZXJ5"

          "[/ru/]sdns://AgcAAAAAAAAACTc3Ljg4LjguOAAZY29tbW9uLmRvdC5kbnMueWFuZGV4Lm5ldAovZG5zLXF1ZXJ5"

          "[/su/]sdns://AgcAAAAAAAAACTc3Ljg4LjguOAAZY29tbW9uLmRvdC5kbnMueWFuZGV4Lm5ldAovZG5zLXF1ZXJ5"
        ];

        cache_optimistic = true;

        aaaa_disabled = true;
      };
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
