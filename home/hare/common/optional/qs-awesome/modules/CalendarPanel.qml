import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.shared

Rectangle {
    id: root

    signal closeRequested()

    property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()

    // Calendar formatting must follow LC_TIME, not the general UI locale.
    // POSIX precedence applies: LC_ALL overrides LC_TIME, which overrides LANG.
    readonly property string localeName: {
        const raw = Quickshell.env("LC_ALL")
            || Quickshell.env("LC_TIME")
            || Quickshell.env("LANG")
            || "";
        if (raw === "")
            return "";
        if (raw === "POSIX")
            return "C";
        return raw.split(".")[0].split("@")[0];
    }
    readonly property var locale: localeName !== "" ? Qt.locale(localeName) : Qt.locale()
    readonly property int firstDayOfWeek: locale.firstDayOfWeek
    readonly property string monthTitle:
        locale.standaloneMonthName(viewMonth, Locale.LongFormat) + " " + viewYear

    readonly property var weekdayNames: {
        const names = [];
        for (let i = 0; i < 7; i++) {
            const day = (firstDayOfWeek + i) % 7;
            names.push({
                day: day,
                name: locale.standaloneDayName(day, Locale.ShortFormat).toUpperCase()
            });
        }
        return names;
    }

    readonly property var days: {
        const firstWeekday = new Date(viewYear, viewMonth, 1).getDay();
        const offset = (firstWeekday - firstDayOfWeek + 7) % 7;
        const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
        const daysInPreviousMonth = new Date(viewYear, viewMonth, 0).getDate();
        const todayDate = today;
        const items = [];

        for (let i = 0; i < 42; i++) {
            const monthDay = i - offset + 1;
            const inCurrentMonth = monthDay >= 1 && monthDay <= daysInMonth;
            const day = monthDay < 1
                ? daysInPreviousMonth + monthDay
                : monthDay > daysInMonth
                    ? monthDay - daysInMonth
                    : monthDay;

            items.push({
                day: day,
                weekday: new Date(viewYear, viewMonth, monthDay).getDay(),
                inCurrentMonth: inCurrentMonth,
                isToday: inCurrentMonth
                    && viewYear === todayDate.getFullYear()
                    && viewMonth === todayDate.getMonth()
                    && day === todayDate.getDate()
            });
        }

        return items;
    }

    implicitHeight: content.implicitHeight + 12
    color: Colors.bg
    border.width: 1
    border.color: Colors.border

    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: root.today = new Date()
    }

    ColumnLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 6
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            RecessedPanel {
                implicitWidth: 22
                implicitHeight: 22
                color: previousArea.containsMouse
                    ? Qt.lighter(Colors.bgAlt, 1.06)
                    : Colors.bgAlt

                Text {
                    anchors.centerIn: parent
                    text: "<"
                    color: Colors.textColor
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    font.bold: true
                }

                MouseArea {
                    id: previousArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.viewMonth === 0) {
                            root.viewMonth = 11;
                            root.viewYear -= 1;
                        } else {
                            root.viewMonth -= 1;
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.monthTitle
                horizontalAlignment: Text.AlignHCenter
                color: Colors.fg
                font.family: Config.fontMono
                font.pointSize: Config.fontSize
                font.bold: true
            }

            RecessedPanel {
                implicitWidth: 42
                implicitHeight: 22
                color: todayArea.containsMouse
                    ? Qt.lighter(Colors.bgAlt, 1.06)
                    : Colors.bgAlt

                Text {
                    anchors.centerIn: parent
                    text: "TODAY"
                    color: Colors.textColor
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                }

                MouseArea {
                    id: todayArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.today = new Date();
                        root.viewYear = root.today.getFullYear();
                        root.viewMonth = root.today.getMonth();
                    }
                }
            }

            RecessedPanel {
                implicitWidth: 22
                implicitHeight: 22
                color: nextArea.containsMouse
                    ? Qt.lighter(Colors.bgAlt, 1.06)
                    : Colors.bgAlt

                Text {
                    anchors.centerIn: parent
                    text: ">"
                    color: Colors.textColor
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    font.bold: true
                }

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.viewMonth === 11) {
                            root.viewMonth = 0;
                            root.viewYear += 1;
                        } else {
                            root.viewMonth += 1;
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
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    font.bold: true
                }

                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.border
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Layout.rightMargin: 4
            columns: 7
            columnSpacing: 2
            rowSpacing: 0

            Repeater {
                model: root.weekdayNames

                delegate: Text {
                    required property var modelData

                    Layout.fillWidth: true
                    text: modelData.name
                    horizontalAlignment: Text.AlignHCenter
                    color: modelData.day === 0 || modelData.day === 6
                        ? Colors.matchColor
                        : Colors.fg
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: daysGrid.implicitHeight + 8
            color: Colors.bgAlt
            border.width: 1
            border.color: Colors.border

            GridLayout {
                id: daysGrid

                anchors.fill: parent
                anchors.margins: 4
                columns: 7
                columnSpacing: 2
                rowSpacing: 2

                Repeater {
                    model: root.days

                    delegate: Rectangle {
                        required property var modelData

                        readonly property bool isWeekend:
                            modelData.inCurrentMonth
                            && (modelData.weekday === 0 || modelData.weekday === 6)

                        Layout.fillWidth: true
                        Layout.preferredHeight: 24
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.day + (modelData.isToday ? "*" : "")
                            color: modelData.isToday
                                ? Colors.accentColor
                                : isWeekend
                                    ? Colors.matchColor
                                    : modelData.inCurrentMonth
                                        ? Colors.textColor
                                        : Colors.mutedText
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                            font.bold: modelData.isToday
                            font.underline: modelData.isToday
                        }
                    }
                }
            }
        }
    }
}
