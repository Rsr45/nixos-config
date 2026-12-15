pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string kind: "down"     // down | wired | wifi
    property string iface: ""
    property string ip: ""
    property string linkSpeed: ""    // Mb/s
    property string quality: ""      // link quality from /proc/net/wireless
    property string ssid: ""
    property string bitrate: ""
    property string frequency: ""
    property real pingMs: -1
    property string dns: ""

    readonly property bool connected: kind !== "down" && ip.length > 0
    readonly property bool isWifi: kind === "wifi"

    // ───────── REF COUNT ─────────
    property int refCount: 0

    onIfaceChanged: {
        pingMs = -1;

        if (iface.length > 0)
            dnsProcess.running = true;
        else
            dns = "";
    }

    // ───────── NETWORK INFORMATION ─────────
    Timer {
        interval: 3000
        repeat: true
        running: root.refCount > 0
        triggeredOnStart: true
        onTriggered: infoProcess.running = true
    }

    Process {
        id: infoProcess

        // Fields: kind|interface|ip|ssid|frequency|bitrate|quality|speed
        command: ["sh", "-c",
            "dev=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i==\"dev\"){print $(i+1); exit}}'); "
            + "if [ -z \"$dev\" ]; then "
            + "for d in /sys/class/net/*; do n=${d##*/}; [ \"$n\" = lo ] && continue; "
            + "[ -f \"$d/operstate\" ] && [ \"$(cat \"$d/operstate\")\" = up ] || continue; "
            + "ip -4 -o addr show dev \"$n\" scope global 2>/dev/null | grep -q . && { dev=$n; break; }; "
            + "done; "
            + "fi; "
            + "if [ -z \"$dev\" ]; then echo 'down|||||||'; exit; fi; "
            + "if [ -d \"/sys/class/net/$dev/wireless\" ]; then kind=wifi; else kind=wired; fi; "
            + "ip=$(ip -4 -o addr show dev \"$dev\" scope global 2>/dev/null | awk '{split($4,a,\"/\"); print a[1]; exit}'); "
            + "if [ -z \"$ip\" ]; then echo \"$kind|$dev|||||\"; exit; fi; "
            + "if [ \"$kind\" = wifi ]; then "
            + "link=$(iw dev \"$dev\" link 2>/dev/null); "
            + "ssid=$(printf '%s\\n' \"$link\" | sed -n 's/^[[:space:]]*SSID: //p' | head -n1); "
            + "freq=$(printf '%s\\n' \"$link\" | sed -n 's/^[[:space:]]*freq: //p' | head -n1); "
            + "bitrate=$(printf '%s\\n' \"$link\" | sed -n 's/^[[:space:]]*tx bitrate: //p' | head -n1); "
            + "quality=$(awk -v d=\"$dev:\" '$1==d {q=$3; gsub(/\\./,\"\",q); print q; exit}' /proc/net/wireless 2>/dev/null); "
            + "echo \"wifi|$dev|$ip|$ssid|$freq|$bitrate|$quality|\"; "
            + "else "
            + "speed=$(cat \"/sys/class/net/$dev/speed\" 2>/dev/null || echo 0); "
            + "echo \"wired|$dev|$ip|||||$speed\"; "
            + "fi"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split("|");
                const nextKind = parts[0] || "down";

                root.kind = nextKind;
                root.iface = parts[1] || "";
                root.ip = parts[2] || "";

                if (nextKind === "wifi") {
                    root.ssid = parts[3] || "";
                    root.frequency = parts[4] || "";
                    root.bitrate = parts[5] || "";
                    root.quality = parts[6] || "";
                    root.linkSpeed = "";
                } else if (nextKind === "wired") {
                    root.linkSpeed = parts[7] || "";
                    root.ssid = "";
                    root.frequency = "";
                    root.bitrate = "";
                    root.quality = "";
                } else {
                    root.linkSpeed = "";
                    root.ssid = "";
                    root.frequency = "";
                    root.bitrate = "";
                    root.quality = "";
                }
            }
        }
    }

    // ───────── PING ─────────
    Timer {
        interval: 5000
        repeat: true
        running: root.refCount > 0 && root.connected
        triggeredOnStart: true
        onTriggered: pingProcess.running = true
    }

    Process {
        id: pingProcess

        command: ["ping", "-n", "-c", "1", "-W", "1", "1.1.1.1"]
        environment: ({
                LANG: "C",
                LC_ALL: "C"
            })

        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/time[=<]\s*([0-9.]+)\s*ms/);
                root.pingMs = match ? parseFloat(match[1]) : -1;
            }
        }
    }

    // ───────── DNS ─────────
    Timer {
        interval: 60000
        repeat: true
        running: root.refCount > 0 && root.connected
        onTriggered: dnsProcess.running = true
    }

    Process {
        id: dnsProcess

        command: ["sh", "-c",
            "dns=$(resolvectl dns " + root.iface + " 2>/dev/null | sed -n 's/.*: //p' | awk '{print $1}' | head -n1); "
            + "if [ -z \"$dns\" ]; then dns=$(nmcli -t -f IP4.DNS dev show " + root.iface + " 2>/dev/null | awk -F: '/^IP4.DNS/{print $2; exit}'); fi; "
            + "if [ -z \"$dns\" ]; then dns=$(awk '/^nameserver/{print $2; exit}' /etc/resolv.conf 2>/dev/null); fi; "
            + "printf '%s' \"$dns\""
        ]

        stdout: StdioCollector {
            onStreamFinished: root.dns = text.trim()
        }
    }
}
