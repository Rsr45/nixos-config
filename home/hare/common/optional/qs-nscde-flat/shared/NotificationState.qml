pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property bool centerOpen: false
    property bool dnd: false
    property int unread: 0

    onCenterOpenChanged: {
        if (centerOpen)
            unread = 0;
    }
}
