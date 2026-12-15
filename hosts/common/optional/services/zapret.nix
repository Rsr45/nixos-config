{pkgs, ...}: let
  autoHosts = "/var/lib/zapret2/auto-hosts.txt";
  autodetect = {
    enable = true;
    file = autoHosts;
  };
  # Microsoft's servers accept the TCP MD5 fake, which breaks TLS.
  # Their early RSTs also make autodetection add Microsoft hosts.
  microsoft = [
    "microsoftonline.com"
    "microsoft.com"
  ];
  discordHosts = [
    "discord.com"
    "discord.gg"
    "discord.media"
    "discordapp.com"
    "discordapp.net"
  ];
in {
  services.zapret2 = {
    enable = true;
    files = ["zapret-lib" "zapret-obfs" "zapret-antidpi"];
    profiles = {
      http = {
        priority = 1;
        hosts.autodetect = autodetect;
        hosts.include = discordHosts;
        hosts.exclude = microsoft;
        parameters = [
          "--filter-tcp=80"
          "--filter-l7=http"
          "--payload=http_req"
          "--lua-desync=fake:blob=fake_default_http:tcp_md5"
          "--lua-desync=multisplit:pos=method+2"
        ];
      };
      tls = {
        priority = 2;
        hosts.autodetect = autodetect;
        hosts.include = discordHosts;
        hosts.exclude = microsoft;
        parameters = [
          "--filter-tcp=443"
          "--filter-l7=tls"
          "--payload=tls_client_hello"
          "--lua-desync=fake:blob=fake_default_tls:tcp_md5:repeats=1"
        ];
      };
      quic = {
        priority = 3;
        hosts.include = discordHosts;
        hosts.exclude = microsoft;
        parameters = [
          "--filter-udp=443"
          "--filter-l7=quic"
          "--hostlist=${autoHosts}"
          "--payload=quic_initial"
          "--lua-desync=fake:blob=fake_default_quic:repeats=6"
        ];
      };
    };
  };

  systemd.services."nfqws2@default".serviceConfig.ExecStartPre =
    "${pkgs.coreutils}/bin/touch ${autoHosts}";
}
