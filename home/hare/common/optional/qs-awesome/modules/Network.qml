import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.shared
import qs.services

Rectangle {
    id: root

    Layout.alignment: Qt.AlignVCenter

    implicitHeight: 20
    implicitWidth: content.implicitWidth + 16

    radius: 0
    color: Colors.bg
    border.width: 0
    border.color: Colors.border

    Component.onCompleted: NetworkUsage.refCount++
    Component.onDestruction: NetworkUsage.refCount--

    function networkText() {
        if (NetworkUsage.kind === "wired") {
            if (!NetworkUsage.connected)
                return "E: down";

            return "E: " + NetworkUsage.ip
                + " (" + root.linkSpeedText(NetworkUsage.linkSpeed) + ")";
        }

        if (NetworkUsage.kind === "wifi") {
            if (!NetworkUsage.connected)
                return "W: down";

            const details = [];

            if (NetworkUsage.quality.length > 0)
                details.push(("00" + NetworkUsage.quality).slice(-3) + "%");
            if (NetworkUsage.ssid.length > 0)
                details.push("at " + NetworkUsage.ssid);

            const link = [];
            if (NetworkUsage.bitrate.length > 0)
                link.push(root.bitrateText(NetworkUsage.bitrate));
            if (NetworkUsage.frequency.length > 0)
                link.push(root.frequencyText(NetworkUsage.frequency));
            if (link.length > 0)
                details.push(link.join(" / "));

            return "W: " + (details.length > 0 ? "(" + details.join(", ") + ") " : "")
                + NetworkUsage.ip;
        }

        return "NET: down";
    }

    function linkSpeedText(value) {
        const speed = parseInt(value, 10);

        if (!speed || speed <= 0)
            return "?";
        if (speed === 2500)
            return "2.5 Gbit/s";
        if (speed > 1000)
            return Math.round(speed / 1000) + " Gbit/s";
        return speed + " Mbit/s";
    }

    function bitrateText(value) {
        const match = value.match(/^([0-9.]+)\s*([GMk])Bit\/s/);
        return match ? match[1] + " " + match[2] + "b/s" : value;
    }

    function frequencyText(value) {
        const frequency = parseFloat(value);
        return isFinite(frequency) && frequency > 0
            ? (frequency / 1000).toFixed(1) + " GHz"
            : "?";
    }

    function pingText() {
        if (!NetworkUsage.connected)
            return "ping --";
        return "ping " + (NetworkUsage.pingMs >= 0 ? Math.round(NetworkUsage.pingMs) + "ms" : "--");
    }

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 4

        Text {
            text: root.networkText()
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: Colors.fg
        }

        Text {
            text: root.pingText()
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: Colors.fg
        }

        Text {
            visible: NetworkUsage.connected && NetworkUsage.dns.length > 0
            text: "dns " + NetworkUsage.dns
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: Colors.fg
        }
    }
}
