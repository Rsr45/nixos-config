import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.shared

GridLayout {
    id: root
    Layout.alignment: Qt.AlignVCenter
    columns: 5
    rowSpacing: 4
    columnSpacing: 4

    readonly property var workspaceIds: [
        { id: 1 }, { id: 2 }, { id: 3 }, { id: 4 }, { id: 5 },
        { id: 6 }, { id: 7 }, { id: 8 }, { id: 9 }, { id: 10 }
    ]

    Repeater {
        id: workspaceItems
        model: root.workspaceIds

        delegate: Rectangle {
            id: workspaceButton
            required property var modelData
            property bool hovered: false
            readonly property bool isActive: Hyprland.focusedWorkspace !== null
                && Hyprland.focusedWorkspace.id === modelData.id
            readonly property var workspace: {
                const workspaces = Hyprland.workspaces.values;
                for (let i = 0; i < workspaces.length; i++) {
                    if (workspaces[i].id === modelData.id)
                        return workspaces[i];
                }
                return null;
            }
            readonly property bool isOccupied: {
                const toplevels = Hyprland.toplevels.values;
                for (let i = 0; i < toplevels.length; i++) {
                    const toplevel = toplevels[i];
                    if (toplevel.workspace && toplevel.workspace.id === modelData.id)
                        return true;
                }
                return workspace !== null && workspace.toplevels.values.length > 0;
            }

            implicitWidth: 24
            implicitHeight: 26
            color: isActive
                ? Colors.accentColor
                : isOccupied
                    ? Colors.border
                    : hovered ? Qt.lighter(Colors.bgAlt, 1.08) : Colors.bgAlt
            border.width: 1
            border.color: isActive
                ? Colors.accentColor
                : isOccupied ? Qt.lighter(Colors.border, 1.15) : Colors.border

            Text {
                anchors.centerIn: parent
                text: workspaceButton.modelData.id
                color: workspaceButton.isActive
                    ? Colors.bg
                    : Colors.fg
                font.family: Typography.family
                font.pointSize: Typography.workspace
                font.bold: workspaceButton.isActive

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onEntered: workspaceButton.hovered = true
                onExited: workspaceButton.hovered = false

                onClicked: {
                    Hyprland.dispatch(`hl.dsp.focus({ workspace = ${workspaceButton.modelData.id} })`);
                }

                onWheel: wheel => {
                    if (wheel.angleDelta.y > 0)
                        Hyprland.dispatch("hl.dsp.focus({ workspace = \"e-1\" })");
                    else
                        Hyprland.dispatch("hl.dsp.focus({ workspace = \"e+1\" })");
                    wheel.accepted = true;
                }
            }
        }
    }
}
