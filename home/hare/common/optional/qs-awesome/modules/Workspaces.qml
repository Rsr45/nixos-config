import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.shared

RowLayout {
    id: root
    spacing: 0

    readonly property var workspaceIds: [
        {
            id: 1
        },
        {
            id: 2
        },
        {
            id: 3
        },
        {
            id: 4
        },
        {
            id: 5
        },
        {
            id: 6
        },
        {
            id: 7
        },
        {
            id: 8
        },
        {
            id: 9
        },
        {
            id: 10
        }
    ]

    // These are intentionally separate so the empty and occupied states can be
    // recolored independently later without touching the state logic.
    property color emptyColor: Colors.bg
    property color occupiedColor: Colors.bg
    property color selectedColor: Colors.accentColor
    property color selectedMarkerColor: Colors.fg

    // Toggle: false shows all 10 workspaces, true shows only occupied ones.
    property bool showOnlyOccupied: true

    function isWorkspaceOccupied(wid) {
        const toplevels = Hyprland.toplevels.values;
        for (let i = 0; i < toplevels.length; i++) {
            const toplevel = toplevels[i];
            if (toplevel.workspace && toplevel.workspace.id === wid)
                return true;
        }

        const workspaces = Hyprland.workspaces.values;
        for (let i = 0; i < workspaces.length; i++) {
            if (workspaces[i].id === wid)
                return workspaces[i].toplevels.values.length > 0;
        }
        return false;
    }

    readonly property var visibleWorkspaceIds: {
        if (!showOnlyOccupied)
            return workspaceIds;
        // Always keep the focused workspace visible, even when it is empty,
        // so switching to a new workspace does not make it disappear.
        return workspaceIds.filter(ws => isWorkspaceOccupied(ws.id)
            || (Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === ws.id));
    }

    Repeater {
        // model: root.workspaceIds
        model: root.visibleWorkspaceIds

        delegate: Rectangle {
            id: workspaceButton

            required property var modelData
            property bool hovered: false

            readonly property bool isSelected: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData.id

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

            readonly property color stateColor: isSelected ? root.selectedColor : isOccupied ? root.occupiedColor : root.emptyColor

            implicitWidth: 20
            implicitHeight: Common.barHeight
            // Layout.fillHeight: true
            color: stateColor
            border.width: 0

            Text {
                anchors.centerIn: parent

                text: workspaceButton.modelData.id
                color: workspaceButton.isSelected ? Colors.bg : workspaceButton.hovered ? Colors.accentColor : Colors.fg

                font.family: Config.fontMono
                font.pointSize: Config.fontSize
                font.bold: workspaceButton.isSelected

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }
            }

            // dwm-style selected-tag corner marker.
            Rectangle {
                visible: workspaceButton.isOccupied

                anchors.top: parent.top
                anchors.left: parent.left

                width: 4
                height: 4
                color: root.selectedMarkerColor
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
