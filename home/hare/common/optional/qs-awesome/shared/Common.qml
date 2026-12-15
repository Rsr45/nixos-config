pragma Singleton

import QtQuick
import Quickshell
import qs.shared

Singleton {
  // Master switch for the built-in notification daemon (Quickshell's
  // NotificationServer). Set to false to let another daemon such as dunst or
  // mako own org.freedesktop.Notifications.
  readonly property bool cEnableNotificationDaemon: true

  readonly property int barHeight: 20
  // Keep in sync with Hyprland's general:gaps_out.
  readonly property int gapsOut: 20
}
