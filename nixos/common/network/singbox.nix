{ config, host, ... }:

let
  direct_domain = [
    # common
    ".cn"
    # self
    "dmit.io"
    "koumakan.cc"
    # ipinfo
    "ipify.org"
    "ip-api.com"
    "ipapi.co"
    "ipinfo.io"
    # work
    "fmsh.com"
    "deepseek.com"
  ];
  direct_ip = [
    "179.253.227.67"
    "64.186.227.108"
  ];
  direct_process = [
    "dota2"
  ];
  proxy_domain = [
    "dmhy.org"
  ];
  proxy_ip = [
    "2000::/3"
  ];
in
{
  services.sing-box = {
    enable = true;
    settings = {
      log.level = "warn";
      endpoints = [
        {
          tag = "headscale-ep";
          type = "tailscale";
          control_url = "https://tailscale.koumakan.cc:34369";
          detour = "direct-out";
          hostname = host.hostname;
          system_interface = true;
          system_interface_name = "tailscale";
          auth_key._secret = config.sops.secrets."tailscale/auth-key".path;
        }
      ];
      inbounds = [
        {
          tag = "tun-in";
          type = "tun";
          address = [
            "172.22.0.1/30"
            "fdfe:dcba:9876::1/126"
          ];
          # Explicit addresses avoid address-only DNS hijacking in 1.14.6.
          dns_address = [
            "172.22.0.2"
            "fdfe:dcba:9876::2"
          ];
          auto_route = true;
          # auto_redirect = true;
          strict_route = true;
        }
      ];
      dns = {
        servers = [
          {
            tag = "dns-local";
            type = "udp";
            server = "114.114.114.114";
            detour = "direct-out";
          }
          {
            tag = "dns-proxy";
            type = "tls";
            server = "1.1.1.1";
            detour = "vless-out";
          }
          {
            tag = "dns-headscale";
            type = "tailscale";
            endpoint = "headscale-ep";
            accept_default_resolvers = false;
            accept_search_domain = true;
          }
          {
            tag = "dns-hosts";
            type = "hosts";
            predefined = {
              "singbox.koumakan.cc" = [
                "179.253.227.67"
                "64.186.227.108"
              ];
              "tailscale.koumakan.cc" = [ "106.14.245.151" ];
            };
          }
        ];
        rules = [
          {
            action = "route";
            domain_suffix = [
              "singbox.koumakan.cc"
              "tailscale.koumakan.cc"
            ];
            server = "dns-hosts";
          }
          {
            action = "route";
            domain_suffix = [ "tailscale.internal" ];
            server = "dns-headscale";
          }
          # Return NOERROR with no AAAA answers locally, rather than forwarding the query.
          # Keep before upstream selection; unlike route rules, this ends DNS handling here.
          {
            action = "predefined";
            query_type = [ "AAAA" ];
            rule_set = [
              "geosite-cn"
              "geosite-category-game-platforms-download"
            ];
            domain_suffix = direct_domain;
            rcode = "NOERROR";
          }
          {
            action = "route";
            rule_set = [
              "geosite-cn"
              "geosite-category-game-platforms-download"
            ];
            domain_suffix = direct_domain;
            server = "dns-local";
          }
        ];
        final = "dns-proxy";
      };
      outbounds = [
        {
          tag = "direct-out";
          type = "direct";
          # Resolve domain-based HTTP/SOCKS targets locally, bypassing DNS rules; use IPv4.
          domain_resolver = {
            server = "dns-local";
            strategy = "ipv4_only";
          };
          connect_timeout = "10s";
          tcp_fast_open = true;
        }
        {
          tag = "vless-out";
          type = "vless";
          server._secret = config.sops.secrets."singbox/server".path;
          server_port = 443;
          uuid._secret = config.sops.secrets."singbox/uuid".path;
          tls = {
            enabled = true;
            disable_sni = true;
          };
          transport = {
            type = "ws";
            path = "/notify";
            max_early_data = 2048;
          };
          connect_timeout = "10s";
          tcp_fast_open = true;
        }
      ];
      route = {
        find_process = true;
        rule_set = [
          {
            tag = "geosite-cn";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-cn.srs";
            http_client.detour = "vless-out";
          }
          {
            tag = "geosite-category-game-platforms-download";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geosite/rule-set/geosite-category-game-platforms-download.srs";
            http_client.detour = "vless-out";
          }
          {
            tag = "geoip-cn";
            type = "remote";
            format = "binary";
            url = "https://raw.githubusercontent.com/SagerNet/sing-geoip/rule-set/geoip-cn.srs";
            http_client.detour = "vless-out";
          }
        ];
        rules = [
          { action = "sniff"; }
          {
            action = "hijack-dns";
            protocol = "dns";
          }
          {
            action = "route";
            ip_cidr = [ "100.64.10.0/24" ];
            outbound = "headscale-ep";
          }
          {
            action = "route";
            process_name = direct_process;
            outbound = "direct-out";
          }
          {
            action = "route";
            domain_suffix = proxy_domain;
            ip_cidr = proxy_ip;
            outbound = "vless-out";
          }
          {
            action = "route";
            ip_is_private = true;
            rule_set = [
              "geosite-cn"
              "geosite-category-game-platforms-download"
              "geoip-cn"
            ];
            domain_suffix = direct_domain;
            ip_cidr = direct_ip;
            outbound = "direct-out";
          }
        ];
        final = "vless-out";
        auto_detect_interface = true;
        # Bootstrap proxy nodes from static hosts.
        default_domain_resolver = "dns-hosts";
      };
      experimental = {
        # Persist downloaded rule-sets; DNS answer persistence requires store_dns.
        cache_file.enabled = true;
        clash_api = {
          external_controller = "127.0.0.1:9090";
          external_ui = "ui";
          external_ui_download_url = "https://github.com/haishanh/yacd/archive/gh-pages.zip";
        };
      };
    };
  };

  networking.search = [ "tailscale.internal" ];
}
