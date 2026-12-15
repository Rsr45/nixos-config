import QtQuick
import QtQuick.Layouts
import qs.modules
import qs.shared

RowLayout {
    Layout.fillHeight: true
    spacing: 8

    NotificationBell {
        Layout.alignment: Qt.AlignVCenter
    }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    Item {
        Layout.preferredWidth: 56
        Layout.preferredHeight: 56
        Layout.alignment: Qt.AlignVCenter

        // Clicking the clock toggles the calendar popup.
        AnalogClockSkeumorpic {
            anchors.fill: parent

            backgroundColor: Colors.clockBackground
            innerBorderColor: Colors.innerBorderColor
            tickColor: Colors.tickColor
            dotMarkerColor: Colors.accentColor
            hourHandColor: Colors.hourHandColor
            minuteHandColor: Colors.minuteHandColor
            secondHandColor: Colors.secondHandColor
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: UiState.calendarOpen = !UiState.calendarOpen
        }
    }

    Separator {
        Layout.alignment: Qt.AlignVCenter
    }

    // Maze speaker grid:
    // SpeakerGrid {
    //     Layout.alignment: Qt.AlignVCenter
    // }

    // Dense horizontal line speaker grid:
    // SpeakerGridLines {
    //     Layout.alignment: Qt.AlignVCenter
    // }
}
