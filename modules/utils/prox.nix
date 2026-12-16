{ config, lib, pkgs, ... }:

{
    services.zapret2 = {
        enable = true;
        presets = [ "yt-global-bypass" ];
        defaultPreset = "yt-global-bypass";

        extraPresets.yt-global-bypass = {
            description = "YouTube global bypass";

            hostlistExclude = [
                "api.noctalia.dev"
                "api.open-meteo.com"
                "arsenal.army"
                "qwen.ai"
                "ru" "su" "рф"
            ];

            profiles = [
                {
                    filter = { tcp = "443"; l7 = [ "tls" ]; };
                    payload = [ "tls_client_hello" ];
                    desync = [
                        "multidisorder:pos=1,sniext+1,host+1,midsld-2,midsld,midsld+2,endhost-1"
                        "fake:blob=fake_default_tls:optional:tcp_seq=-10000:tcp_ack=-66000:badsum:tls_mod=rnd,dupsid,sni=rzd.ru:repeats=4"
                    ];
                    hostlist = [
                        "youtube.com" "www.youtube.com" "m.youtube.com" "youtu.be"
                        "youtube-nocookie.com" "ytimg.com" "ggpht.com" "youtubei.googleapis.com" "googlevideo.com"
                    ];
                }

                {
                    filter = { udp = "443"; l7 = [ "quic" ]; };
                    payload = [ "quic_initial" ];
                    desync = [ "fake:blob=fake_default_quic:repeats=6" ];
                    hostlist = [ "youtube.com" "googlevideo.com" "youtubei.googleapis.com" ];
                }

                {
                    filter = { tcp = "80"; l7 = [ "http" ]; };
                    payload = [ "http_req" ];
                    desync = [ "fake:blob=fake_default_http:tcp_ts=-1000:repeats=6" ];
                }

                {
                    filter = { tcp = "443"; l7 = [ "tls" ]; };
                    payload = [ "tls_client_hello" ];
                    desync = [ "fake:blob=fake_default_tls:tcp_ts=-1000:repeats=6" ];
                }

                {
                    filter = { udp = "443"; l7 = [ "quic" ]; };
                    payload = [ "quic_initial" ];
                    desync = [ "fake:blob=fake_default_quic:repeats=6" ];
                }
            ];
        };
    };

    systemd.services.tg-proxy = let secret = "ad05cde478f3dfba26dadbf5daacf6fa"; in {
        description = "TG Proxy Rust (MTProto WebSocket Bridge)";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        serviceConfig = {
            Type = "simple";
            ExecStart = let scrt = if secret != "" then "--secret ${secret}" else "";
                in "${pkgs.tg-proxy}/bin/tg-proxy --host 0.0.0.0 ${scrt}";
            Restart = "on-failure";
            RestartSec = 5;
            StartLimitBurst = 3;
        };
    };

    # services.tailscale = {
    #     enable = true;
    #     authKeyFile = pkgs.writeText "tailscale-authkey" "tskey-auth-kB4KCd4HqP11CNTRL-m9MvWec2nrNZbVcmWCQRsNTv4XPG1zxk";
    # };
}
