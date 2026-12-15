import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.shared

Scope {
    id: calendarRoot

    LazyLoader {
        active: UiState.calendarOpen

        PanelWindow {
            anchors.bottom: true
            margins.bottom: 100
            exclusiveZone: 0

            implicitWidth: 340
            implicitHeight: 280
            color: "transparent"

            Rectangle {
                id: panel

                anchors.fill: parent

                property date today: new Date()
                property int viewYear: today.getFullYear()
                property int viewMonth: today.getMonth()

                readonly property var monthNames: [
                    "January", "February", "March", "April", "May", "June",
                    "July", "August", "September", "October", "November", "December"
                ]
                readonly property var weekdayNames: [
                    "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"
                ]
                readonly property string monthTitle: monthNames[viewMonth] + " " + viewYear

                readonly property var days: {
                    const firstWeekday = new Date(viewYear, viewMonth, 1).getDay();
                    const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
                    const todayDate = today;
                    const items = [];

                    for (let i = 0; i < 42; i++) {
                        const day = i - firstWeekday + 1;
                        const valid = day >= 1 && day <= daysInMonth;
                        items.push({
                            day: valid ? day : 0,
                            isToday: valid
                                && viewYear === todayDate.getFullYear()
                                && viewMonth === todayDate.getMonth()
                                && day === todayDate.getDate()
                        });
                    }

                    return items;
                }

                color: "transparent"

                Timer {
                    interval: 60000
                    repeat: true
                    running: true
                    onTriggered: panel.today = new Date()
                }

                Rectangle {
                    anchors.fill: parent

                    gradient: Gradient {
                        GradientStop {
                            position: 0.0
                            color: Colors.panelTop
                        }
                        GradientStop {
                            position: 0.45
                            color: Colors.panelColor
                        }
                        GradientStop {
                            position: 1.0
                            color: Colors.panelBottom
                        }
                    }
                }

                // Raised outer bevel.
                Rectangle {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    height: 2
                    color: Colors.panelLight
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        left: parent.left
                    }
                    width: 2
                    color: Colors.panelLight
                }

                Rectangle {
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                    }
                    height: 2
                    color: Colors.panelShadow
                }

                Rectangle {
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
                    }
                    width: 2
                    color: Colors.panelShadow
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    color: "transparent"
                    border.width: 1
                    border.color: Colors.panelRecess
                }

                // Bottom status bar, attached to the inner frame.
                Rectangle {
                    id: bottomBar

                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        margins: 4
                    }

                    height: 28
                    color: Colors.panelDark

                    Rectangle {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                        }
                        height: 1
                        color: Colors.panelShadow
                    }

                    Rectangle {
                        anchors {
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                        }
                        height: 1
                        color: Colors.panelLight
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 4

                        Text {
                            Layout.fillWidth: true
                            text: "TODAY  " + Qt.formatDate(panel.today, "dd MMM yyyy")
                            color: Colors.panelLight
                            font.family: Typography.family
                            font.pointSize: Typography.small
                        }

                        RecessedPanel {
                            implicitWidth: 46
                            implicitHeight: 20
                            color: todayArea.containsMouse
                                ? Qt.lighter(Colors.panelRecess, 1.06)
                                : Colors.panelRecess

                            Text {
                                anchors.centerIn: parent
                                text: "TODAY"
                                color: Colors.textColor
                                font.family: Typography.family
                                font.pointSize: Typography.small
                            }

                            MouseArea {
                                id: todayArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    panel.today = new Date();
                                    panel.viewYear = panel.today.getFullYear();
                                    panel.viewMonth = panel.today.getMonth();
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        bottom: bottomBar.top
                        margins: 8
                    }
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RecessedPanel {
                            implicitWidth: 22
                            implicitHeight: 22
                            color: previousArea.containsMouse
                                ? Qt.lighter(Colors.panelRecess, 1.06)
                                : Colors.panelRecess

                            Text {
                                anchors.centerIn: parent
                                text: "<"
                                color: Colors.textColor
                                font.family: Typography.family
                                font.pointSize: Typography.label
                                font.bold: true
                            }

                            MouseArea {
                                id: previousArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (panel.viewMonth === 0) {
                                        panel.viewMonth = 11;
                                        panel.viewYear -= 1;
                                    } else {
                                        panel.viewMonth -= 1;
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: panel.monthTitle
                            horizontalAlignment: Text.AlignHCenter
                            color: Colors.panelLight
                            font.family: Typography.family
                            font.pointSize: Typography.heading
                            font.bold: true
                        }

                        RecessedPanel {
                            implicitWidth: 22
                            implicitHeight: 22
                            color: nextArea.containsMouse
                                ? Qt.lighter(Colors.panelRecess, 1.06)
                                : Colors.panelRecess

                            Text {
                                anchors.centerIn: parent
                                text: ">"
                                color: Colors.textColor
                                font.family: Typography.family
                                font.pointSize: Typography.label
                                font.bold: true
                            }

                            MouseArea {
                                id: nextArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (panel.viewMonth === 11) {
                                        panel.viewMonth = 0;
                                        panel.viewYear += 1;
                                    } else {
                                        panel.viewMonth += 1;
                                    }
                                }
                            }
                        }

                        RecessedPanel {
                            implicitWidth: 22
                            implicitHeight: 22

                            Text {
                                anchors.centerIn: parent
                                text: "X"
                                color: closeArea.containsMouse ? Colors.matchColor : Colors.textColor
                                font.family: Typography.family
                                font.pointSize: Typography.small
                                font.bold: true
                            }

                            MouseArea {
                                id: closeArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: UiState.calendarOpen = false
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 2
                        color: Colors.panelShadow

                        Rectangle {
                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                            }
                            height: 1
                            color: Colors.panelLight
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        columns: 7
                        columnSpacing: 2
                        rowSpacing: 0

                        Repeater {
                            model: panel.weekdayNames

                            delegate: Text {
                                required property var modelData
                                Layout.fillWidth: true
                                text: modelData
                                horizontalAlignment: Text.AlignHCenter
                                color: Colors.panelLight
                                font.family: Typography.family
                                font.pointSize: Typography.small
                            }
                        }
                    }

                    // One recessed well for the whole month, with the dates
                    // sitting inside it rather than each date being its own
                    // recessed cell.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: daysGrid.implicitHeight + 8
                        color: Colors.panelRecess

                        InnerBorder {
                            anchors.fill: parent
                        }

                        GridLayout {
                            id: daysGrid

                            anchors.fill: parent
                            anchors.margins: 4
                            columns: 7
                            columnSpacing: 2
                            rowSpacing: 2

                            Repeater {
                                model: panel.days

                                delegate: Rectangle {
                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 28
                                    color: "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.day > 0
                                            ? modelData.day + (modelData.isToday ? "*" : "")
                                            : ""
                                        color: modelData.isToday
                                            ? Colors.accentColor
                                            : modelData.day > 0
                                                ? Colors.textColor
                                                : "transparent"
                                        font.family: Typography.family
                                        font.pointSize: Typography.body
                                        font.bold: modelData.isToday
                                        font.underline: modelData.isToday
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }
        }
    }
}
