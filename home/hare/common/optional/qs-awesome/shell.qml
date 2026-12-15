//@ pragma UseQApplication
import Quickshell
import QtQuick
// import qs.shared

Scope {
    Bar {}
    Osd {}
    // Notifications.qml handles Common.cEnableNotificationDaemon itself so the
    // notification center/calendar stays available when the daemon is off.
    Notifications {}
    // LazyLoader {
    //     active: Common.cEnableNotificationDaemon
    //     source: "Notifications.qml"
    // }
    WallpaperPicker {}
}
