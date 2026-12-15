import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.shared
import qs.services

Rectangle {
    id: root

    Layout.alignment: Qt.AlignVCenter

    implicitHeight: 20
    implicitWidth: content.implicitWidth + 6

    radius: 0
    color: Colors.bg
    border.width: 0
    border.color: Colors.border

    Component.onCompleted: SystemUsage.refCount++
    Component.onDestruction: SystemUsage.refCount--

    readonly property real warnThreshold: 0.85
    readonly property real warnTemp: 80
    readonly property bool usageHot: SystemUsage.gpuPerc >= warnThreshold
    readonly property bool tempHot: SystemUsage.gpuTemp >= warnTemp
    readonly property bool vramHot: SystemUsage.gpuVramTotal > 0
        && (SystemUsage.gpuVramUsed / SystemUsage.gpuVramTotal) >= warnThreshold

    // VRAM display unit:
    //   "GiB"   -> used and total in GiB
    //   "MiB"   -> used and total in MiB, zero-padded to the total's width
    //   "Mixed" -> used in MiB, total in GiB
    property string vramUnit: "Mixed"
    readonly property int vramDigits: SystemUsage.gpuVramTotal > 0
        ? String(Math.round(SystemUsage.gpuVramTotal)).length
        : 4

    function pad2(value) {
        return String(Math.max(0, Math.round(value))).padStart(2, "0");
    }

    function formatMiB(mib) {
        return String(Math.max(0, Math.round(mib))).padStart(root.vramDigits, "0") + "MiB";
    }

    function formatGiB(mib) {
        // Always show one decimal and a comma: 8 GiB -> "8,0GiB", 1228 MiB -> "1,2GiB".
        return (mib / 1024).toFixed(1).replace(".", ",") + "GiB";
    }

    function formatVramUsed(mib) {
        return root.vramUnit === "GiB" ? root.formatGiB(mib) : root.formatMiB(mib);
    }

    function formatVramTotal(mib) {
        return root.vramUnit === "MiB" ? root.formatMiB(mib) : root.formatGiB(mib);
    }

    // ───── Content (horizontal layout) ─────
    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Text {
            text: "󰢮"
            font.pointSize: Config.fontSize
            font.family: Config.fontIcon
            color: Colors.fg
        }

        Text {
            text: root.pad2(SystemUsage.gpuPerc * 100) + "%"
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: root.usageHot ? "#ff5555" : Colors.fg
        }

        Text {
            text: root.pad2(SystemUsage.gpuTemp) + "°C"
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: root.tempHot ? "#ff5555" : Colors.fg
        }

        // Text {
        //     text: root.formatVramUsed(SystemUsage.gpuVramUsed) + "/"
        //         + root.formatVramTotal(SystemUsage.gpuVramTotal)
        //     font.pointSize: Config.fontSize
        //     font.family: Config.fontMono
        //     color: root.vramHot ? "#ff5555" : Colors.fg
        // }
    }
}
