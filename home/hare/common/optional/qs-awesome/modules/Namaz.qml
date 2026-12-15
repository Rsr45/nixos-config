import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.shared

Rectangle {
    id: root

    Layout.alignment: Qt.AlignVCenter

    implicitHeight: 20
    implicitWidth: content.implicitWidth + 6

    radius: 0
    color: Colors.bg
    border.width: 0
    border.color: Colors.border

    property var days: []
    property string source: ""
    property bool loaded: false
    property bool popupOpen: false

    property string nextName: ""
    property string nextTime: "--:--"
    property int remaining: 0
    property var nextAt: null
    property date lastFetch: new Date(0)

    readonly property var prayerKeys: ["imsak", "gunes", "ogle", "ikindi", "aksam", "yatsi"]
    readonly property var prayerNames: ["İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı"]

    function dayKey(d) {
        return d.getFullYear() + "-" + d.getMonth() + "-" + d.getDate();
    }

    function timeOnDay(dayOffset, hm) {
        const parts = hm.split(":");
        const d = new Date();
        d.setDate(d.getDate() + dayOffset);
        d.setHours(parseInt(parts[0], 10), parseInt(parts[1], 10), 0, 0);
        return d;
    }

    function recompute() {
        if (!root.days || root.days.length === 0)
            return;

        const now = new Date();
        let next = null;

        for (let d = 0; d < root.days.length; d++) {
            const times = root.days[d].times;
            if (!times)
                continue;

            for (let i = 0; i < root.prayerKeys.length; i++) {
                const value = times[root.prayerKeys[i]];
                if (!value)
                    continue;

                const at = root.timeOnDay(d, value);
                if (at > now && (next === null || at < next.at)) {
                    next = {
                        name: root.prayerNames[i],
                        at: at,
                        day: d
                    };
                }
            }
        }

        if (next === null) {
            root.nextAt = null;
            // The cached day has fully elapsed (e.g. just after midnight).
            if (root.loaded)
                namazProcess.running = true;
            return;
        }

        root.nextName = next.name;
        root.nextTime = Qt.formatDateTime(next.at, "hh:mm");
        root.nextAt = next.at;
        root.remaining = Math.max(0, Math.round((next.at.getTime() - now.getTime()) / 1000));
    }

    // Cheap update used by the timer: no new Date objects and no prayer scan.
    function updateRemaining() {
        if (!root.nextAt) {
            root.remaining = 0;
            return;
        }

        root.remaining = Math.max(0, Math.round((root.nextAt.getTime() - Date.now()) / 1000));
    }

    function formatRemaining(seconds) {
        if (seconds >= 3600) {
            const h = Math.floor(seconds / 3600);
            const m = Math.floor((seconds % 3600) / 60);
            return h + "sa " + m + "dk";
        }
        const m = Math.floor(seconds / 60);
        const s = seconds % 60;
        // return m + "dk " + s + "sn";
        return m + "dk";
    }

    function openPopup(x, y) {
        if (!root.loaded)
            return;

        popup.anchor.item = root;
        // Old: anchored to a 1x1 rect at the cursor, so the panel covered the
        // bar. The default anchor rect already matches the module's bounds.
        // popup.anchor.rect.x = Math.round(x);
        // popup.anchor.rect.y = Math.round(y);
        // popup.anchor.rect.width = 1;
        // popup.anchor.rect.height = 1;

        popup.visible = true;
        root.popupOpen = true;
    }

    function closePopup() {
        popup.visible = false;
        root.popupOpen = false;
    }

    Process {
        id: namazProcess

        running: true
        command: ["namaz"]

        stdout: SplitParser {
            onRead: line => {
                try {
                    const data = JSON.parse(line);
                    if (!data.ok || !data.days || data.days.length === 0)
                        return;

                    root.days = data.days;
                    root.source = data.source || "";
                    root.loaded = true;
                    root.lastFetch = new Date();
                    root.recompute();
                } catch (e) {
                    // Ignore malformed output; the previous values stay visible.
                }
            }
        }
    }

    // Old: recomputed every second (12 new Date objects per tick).
    // Timer {
    //     interval: 1000
    //     running: true
    //     repeat: true
    //
    //     onTriggered: {
    //         root.recompute();
    //
    //         // Refresh once the local date changes so "tomorrow" becomes "today".
    //         if (root.loaded && root.dayKey(new Date()) !== root.dayKey(root.lastFetch))
    //             namazProcess.running = true;
    //     }
    // }

    Timer {
        interval: 30000
        running: true
        repeat: true

        onTriggered: {
            // Refresh once the local date changes so "tomorrow" becomes "today".
            if (root.loaded && root.dayKey(new Date()) !== root.dayKey(root.lastFetch)) {
                namazProcess.running = true;
                return;
            }

            // The cached prayer has passed; move on to the next one.
            if (root.nextAt && root.nextAt.getTime() <= Date.now()) {
                root.recompute();
                if (!root.nextAt)
                    namazProcess.running = true;
                return;
            }

            root.updateRemaining();
        }
    }

    Timer {
        interval: 6 * 60 * 60 * 1000
        running: true
        repeat: true
        onTriggered: namazProcess.running = true
    }

    RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Text {
            text: root.loaded ? root.nextName + " " + root.nextTime + " · " + root.formatRemaining(root.remaining) : "Namaz --:--"
            color: Colors.fg
            font.family: Config.fontMono
            font.pointSize: Config.fontSize
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.RightButton

        onClicked: mouse => {
            if (root.popupOpen)
                root.closePopup();
            else
                root.openPopup(mouse.x, mouse.y);
        }
    }

    PopupWindow {
        id: popup

        anchor.item: root
        // Attach to the module's top edge and grow upward so the panel sits
        // against the bar instead of covering it. Flip moves it below if the
        // bar is at the top of the screen.
        anchor.edges: Edges.Top
        // Old: grew downward, on top of the bar.
        // anchor.gravity: Edges.Bottom
        anchor.gravity: Edges.Top
        anchor.adjustment: PopupAdjustment.Flip | PopupAdjustment.Slide

        visible: false
        grabFocus: true
        color: "transparent"

        // Qt::Popup (grabFocus) closes on an outside click, but the QML state
        // has to follow so the next click can reopen it.
        onClosed: root.popupOpen = false

        implicitWidth: panel.implicitWidth
        implicitHeight: panel.implicitHeight

        Rectangle {
            id: panel

            anchors.fill: parent

            implicitWidth: 190
            implicitHeight: panelContent.implicitHeight + 16

            color: Colors.bg
            border.width: 2
            border.color: Colors.border

            ColumnLayout {
                id: panelContent

                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    text: "Menemen/İzmir"
                    color: Colors.fg
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                    // font.bold: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Colors.border
                }

                Repeater {
                    model: root.prayerKeys

                    delegate: RowLayout {
                        id: prayerRow

                        required property string modelData
                        required property int index

                        Layout.fillWidth: true
                        spacing: 6

                        readonly property string value: (root.days[0] && root.days[0].times) ? root.days[0].times[modelData] : ""
                        readonly property bool upcoming: root.loaded && root.nextName === root.prayerNames[index] && root.nextTime === value

                        Text {
                            Layout.fillWidth: true
                            text: root.prayerNames[index]
                            color: upcoming ? Colors.accent : Colors.fg
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                            font.bold: upcoming
                        }

                        Text {
                            text: prayerRow.value
                            color: upcoming ? Colors.accent : Colors.fg
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                            font.bold: upcoming
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Colors.border
                }

                Text {
                    Layout.fillWidth: true
                    text: root.source === "diyanet" ? "Kaynak: Diyanet" : "Kaynak: Aladhan (Diyanet usulü)"
                    color: Colors.mutedText
                    font.family: Config.fontMono
                    font.pointSize: Config.fontSize
                }
            }
        }
    }
}
