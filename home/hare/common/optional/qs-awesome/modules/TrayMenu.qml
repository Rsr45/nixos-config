import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.shared

PopupWindow {
    id: root

    property var menuHandle: null
    property bool isSubmenu: false
    property var rootMenu: null

    visible: false
    grabFocus: !root.isSubmenu
    color: "transparent"

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: root.isSubmenu ? (Edges.Bottom | Edges.Right) : (Edges.Top | Edges.Right)
    anchor.adjustment: PopupAdjustment.Flip | PopupAdjustment.Slide

    function showAt(item, x, y) {
        if (item) {
            root.anchor.item = item;
            root.anchor.rect.x = x;
            root.anchor.rect.y = y;
        }
        root.visible = true;
        root.anchor.updateAnchor();
    }

    function closeSubmenus(exceptEntry) {
        for (let i = 0; i < menuColumn.children.length; ++i) {
            const entry = menuColumn.children[i];
            if (entry !== exceptEntry && entry.subMenu) {
                entry.subMenu.destroy();
                entry.subMenu = null;
            }
        }
    }

    function hideMenu() {
        closeSubmenus(null);
        root.visible = false;
    }

    onVisibleChanged: {
        if (!root.visible)
            closeSubmenus(null);
    }

    QsMenuOpener {
        id: opener
        menu: root.menuHandle
    }

    Rectangle {
        id: frame

        anchors.fill: parent
        radius: 0
        color: Colors.bg
        border.width: 2
        border.color: Colors.border

        implicitWidth: menuColumn.implicitWidth + 4
        implicitHeight: menuColumn.implicitHeight + 4

        ColumnLayout {
            id: menuColumn

            anchors.fill: parent
            anchors.margins: 2
            spacing: 0

            Repeater {
                model: opener.children

                delegate: Rectangle {
                    id: entry

                    required property var modelData

                    property var subMenu: null

                    Layout.fillWidth: true
                    Layout.preferredWidth: modelData.isSeparator ? 0 : itemRow.implicitWidth + 16
                    Layout.preferredHeight: modelData.isSeparator ? 9 : 24
                    color: "transparent"
                    radius: 0

                    Rectangle {
                        visible: entry.modelData.isSeparator
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 8
                        height: 1
                        color: Colors.border
                    }

                    Rectangle {
                        id: itemBackground

                        visible: !entry.modelData.isSeparator
                        anchors.fill: parent
                        radius: 0
                        color: entryArea.containsMouse && entry.modelData.enabled
                            ? Colors.bgAlt
                            : "transparent"

                        RowLayout {
                            id: itemRow

                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 6

                            Text {
                                visible: entry.modelData.buttonType !== QsMenuButtonType.None
                                text: entry.modelData.checkState === Qt.Checked
                                    ? (entry.modelData.buttonType === QsMenuButtonType.RadioButton ? "●" : "✓")
                                    : ""
                                color: Colors.fg
                                font.family: Config.fontMono
                                font.pointSize: Config.fontSize
                                verticalAlignment: Text.AlignVCenter
                                width: 12
                            }

                            Image {
                                visible: (entry.modelData.icon ?? "") !== ""
                                source: entry.modelData.icon ?? ""
                                sourceSize.width: 14
                                sourceSize.height: 14
                                Layout.preferredWidth: 14
                                Layout.preferredHeight: 14
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }

                            Text {
                                Layout.fillWidth: true
                                text: entry.modelData.text
                                color: entry.modelData.enabled ? Colors.fg : Colors.mutedText
                                font.family: Config.fontMono
                                font.pointSize: Config.fontSize
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: entry.modelData.hasChildren
                                text: "›"
                                color: Colors.mutedText
                                font.family: Config.fontMono
                                font.pointSize: Config.fontSize
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    MouseArea {
                        id: entryArea

                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: !entry.modelData.isSeparator && entry.modelData.enabled

                        onEntered: {
                            root.closeSubmenus(entry);

                            if (entry.modelData.hasChildren)
                                openSubmenu();
                        }

                        onClicked: {
                            if (entry.modelData.hasChildren) {
                                openSubmenu();
                            } else {
                                entry.modelData.triggered();
                                if (root.rootMenu)
                                    root.rootMenu.hideMenu();
                                else
                                    root.hideMenu();
                            }
                        }

                        function openSubmenu() {
                            if (entry.subMenu)
                                return;

                            const component = Qt.createComponent("TrayMenu.qml");
                            if (component.status !== Component.Ready)
                                return;

                            entry.subMenu = component.createObject(root, {
                                "menuHandle": entry.modelData,
                                "isSubmenu": true,
                                "rootMenu": root.rootMenu ? root.rootMenu : root
                            });

                            if (entry.subMenu)
                                entry.subMenu.showAt(entry, entry.width, 0);
                        }
                    }
                }
            }
        }
    }
}
