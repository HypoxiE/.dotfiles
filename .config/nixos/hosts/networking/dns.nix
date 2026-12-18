{...}: {
  services.smartdns = {
    enable = true;

    settings = {
      bind = "127.0.0.1:5300";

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
    };
  };
}
