pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // Global font settings. All sizes below are point sizes (pt), not pixels.
    property string family: "Iosevka Aile"

    // These values preserve the previous pixel-based appearance at 96 DPI
    // (px * 0.75). Change any token directly to use a different point size,
    // for example: body: 12 or heading: 16.
    property real tiny: 6
    property real small: 6.75
    property real body: 7.5
    property real label: 8.25
    property real heading: 9
    property real workspace: 10.5
}
