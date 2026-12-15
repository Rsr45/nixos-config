pragma Singleton
import QtQuick
import Quickshell

Singleton {
    // property color panelTop: "#a0a8a8"
    property color panelTop: "#504945" // Gruvbox base03
    // property color panelColor: "#8b9494"
    property color panelColor: "#3c3836" // Gruvbox base02
    // property color panelBottom: "#7b8585"
    property color panelBottom: "#282828" // Gruvbox base01
    // property color panelLight: "#d8dddd"
    property color panelLight: "#bdae93" // Gruvbox base05
    // property color panelShadow: "#3e4646"
    property color panelShadow: "#504945" // Gruvbox base00
    // property color panelDark: "#5e6868"
    property color panelDark: "#282828" // Gruvbox base01
    // property color panelRecess: "#6f7979"
    // Tint halfway between base01 (panelBottom) and base02 (panelColor).
    property color panelRecess: Qt.rgba(
        (panelBottom.r + panelColor.r) / 2,
        (panelBottom.g + panelColor.g) / 2,
        (panelBottom.b + panelColor.b) / 2,
        1
    )
    // property color innerBorderColor: "#6f7979"
    property color innerBorderColor: "#504945" // Gruvbox base03
    // property color textColor: "#111616"
    property color textColor: "#d5c4a1" // Gruvbox base06
    // property color matchColor: "#c96a4c"
    property color matchColor: "#fb4934" // Gruvbox base08
    // property color accentColor: "#78baba"
    property color accentColor: "#83a598" // Gruvbox base0D
    // property color logoColor: "#111616"
    property color logoColor: "#d5c4a1" // Gruvbox base06

    // property color clockBackground: "#202c2c"
    property color clockBackground: "#1d2021" // Gruvbox base0D
    // property color tickColor: "#eef2f2"
    property color tickColor: "#ebdbb2" // Gruvbox base07
    // property color hourHandColor: "#f4f6f6"
    property color hourHandColor: "#d5c4a1" // Gruvbox base06
    // property color minuteHandColor: "#f4f6f6"
    property color minuteHandColor: "#d5c4a1" // Gruvbox base06
    // property color secondHandColor: "#c96a4c"
    property color secondHandColor: "#fb4934" // Gruvbox base08
}
