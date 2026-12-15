import QtQuick
import qs.shared

Item {
    id: root

    property string path: ""
    property bool selected: false
    property bool showLabel: false
    property string highlightQuery: ""
    property real decodeWidth: 0
    property real decodeHeight: 0

    signal activated()
    signal stepped(int delta)

    function escapeHtml(value) {
        return value
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;");
    }

    function highlightedName() {
        const name = root.path.length > 0 ? root.path.split("/").pop() : "";
        const query = root.highlightQuery;
        if (query.length === 0)
            return escapeHtml(name);

        const lowerName = name.toLowerCase();
        const lowerQuery = query.toLowerCase();
        const opening = "<span style=\"color:" + Colors.matchColor + "; font-weight:bold\">";

        let result = "";
        let start = 0;
        let found = lowerName.indexOf(lowerQuery);

        while (found >= 0) {
            result += escapeHtml(name.slice(start, found));
            result += opening + escapeHtml(name.slice(found, found + query.length)) + "</span>";
            start = found + query.length;
            found = lowerName.indexOf(lowerQuery, start);
        }

        result += escapeHtml(name.slice(start));
        return result;
    }

    Image {
        anchors.fill: parent
        source: root.path.length > 0 ? Qt.resolvedUrl(root.path) : ""
        sourceSize.width: root.decodeWidth > 0 ? root.decodeWidth : width
        sourceSize.height: root.decodeHeight > 0 ? root.decodeHeight : height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        // Keep the previous bitmap visible while the next one decodes. Without
        // this, rapid stepping clears each preview until its new image is ready.
        retainWhileLoading: true
    }

    // The side previews are dimmed so the current wallpaper remains the focus.
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.selected ? 0.0 : 0.42

        Behavior on opacity {
            NumberAnimation {
                duration: 140
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Colors.accentColor : Colors.panelShadow
    }

    Rectangle {
        visible: root.path.length > 0 && (root.selected || root.showLabel)
        anchors {
            left: parent.left
            bottom: parent.bottom
            margins: 12
        }
        height: 26
        width: Math.min(infoRow.implicitWidth + 20, root.width - 24)
        clip: true
        color: "#cc1d2021"
        border.width: 1
        border.color: Colors.panelRecess

        Row {
            id: infoRow
            anchors {
                left: parent.left
                leftMargin: 10
                verticalCenter: parent.verticalCenter
            }
            spacing: 10

            Text {
                text: root.highlightedName()
                textFormat: Text.StyledText
                color: Colors.panelLight
                font.family: Typography.family
                font.pointSize: Typography.small
            }

            Text {
                visible: root.selected
                text: "CLICK TO APPLY"
                color: Colors.accentColor
                font.family: Typography.family
                font.pointSize: Typography.tiny
                font.bold: true
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: root.activated()

        onWheel: wheel => {
            root.stepped(wheel.angleDelta.y > 0 ? -1 : 1);
            wheel.accepted = true;
        }
    }
}
