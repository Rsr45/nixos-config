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
    readonly property bool isHot: SystemUsage.memPerc >= warnThreshold

    function pad2(value) {
        return String(Math.max(0, Math.round(value))).padStart(2, "0");
    }

    // ───── Top usage bar (now horizontal strip) ─────
    // Rectangle {
    //     id: indicatorTrack
    //
    //     anchors.bottom: parent.bottom
    //     anchors.left: parent.left
    //     anchors.right: parent.right
    //     anchors.topMargin: 2
    //     anchors.leftMargin: 3
    //     anchors.rightMargin: 3
    //
    //     height: 2
    //     color: Colors.bgAlt
    //
    //     Rectangle {
    //         id: usageIndicator
    //
    //         anchors.left: parent.left
    //         anchors.top: parent.top
    //         anchors.bottom: parent.bottom
    //
    //         width: parent.width * Math.min(SystemUsage.memPerc, 1.0)
    //
    //         color: root.isHot ? "#ff5555" : Colors.accent
    //
    //         Behavior on width {
    //             NumberAnimation {
    //                 duration: 200
    //                 easing.type: Easing.OutCubic
    //             }
    //         }
    //
    //         Behavior on color {
    //             ColorAnimation {
    //                 duration: 150
    //             }
    //         }
    //     }
    // }

    // ───── Content (now horizontal) ─────
    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Text {
            // text: "󰍛"
            text: ""
            font.family: Config.fontIcon
            font.pointSize: Config.fontSize
            color: root.isHot ? "#ff5555" : Colors.fg
        }

        Text {
            text: root.pad2(SystemUsage.memPerc * 100) + "%"
            font.pointSize: Config.fontSize
            font.family: Config.fontMono
            color: root.isHot ? "#ff5555" : Colors.fg
        }
    }
}
