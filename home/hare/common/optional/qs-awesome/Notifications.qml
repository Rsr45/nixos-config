import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.modules
import qs.shared

// Quickshell's NotificationServer replaces dunst/mako. Only one process can own
// org.freedesktop.Notifications, so keep other notification daemons disabled.
Scope {
    id: notificationsRoot

    // Set Common.cEnableNotificationDaemon to false to let another daemon
    // (dunst, mako, ...) own org.freedesktop.Notifications. The notification
    // server and history UI are then disabled, but the center/calendar stays.
    readonly property bool notificationsEnabled: Common.cEnableNotificationDaemon

    readonly property int maxPersisted: 100
    readonly property int maxBodyLength: 4096

    // Notification history is saved to disk and restored after a reboot.
    // To keep history only for the current session instead, comment out the
    // line below and uncomment the next one:
    // property bool persistHistoryAcrossReboots: true
    property bool persistHistoryAcrossReboots: false

    Component.onCompleted: {
        // Without the loader, nothing will set historyLoaded, so mark it ready
        // immediately when persistence or the built-in daemon is disabled.
        if (!persistHistoryAcrossReboots || !notificationsRoot.notificationsEnabled)
            historyLoaded = true;
    }

    // Popups are addressed by id instead of storing live Notification QObjects
    // in a Repeater model. Qt dereferences QObject model rows while incubating
    // delegates without checking for null, so a notification that is destroyed
    // while its popup is still in the model crashes the shell. The model rows
    // below are plain objects and the live notification is resolved by id.
    property var popups: []
    property var popupIds: []
    property var popupCache: ({})
    property bool popupRefreshQueued: false
    property var history: []
    property var notificationTimes: ({})
    property int timeTick: 0

    // Group notifications from the same application into one stack. The
    // newest notification represents the stack, and count is the total number
    // of notifications currently held for that application.
    readonly property var groupedHistory: {
        const groups = [];
        const byApp = ({});

        for (let i = 0; i < history.length; i++) {
            const item = history[i];
            const appName = String(item.appName || "");
            const key = appName !== "" ? appName : "__unnamed__";
            let group = byApp[key];

            if (!group) {
                group = {
                    key: key,
                    appName: appName,
                    notificationId: item.id,
                    notificationIds: [],
                    count: 0
                };
                byApp[key] = group;
                groups.push(group);
            }

            group.count += 1;
            group.notificationIds.push(item.id);
        }

        return groups;
    }

    property var expandedGroups: ({})

    function isGroupExpanded(key) {
        return expandedGroups[key] === true;
    }

    function toggleGroup(key) {
        const next = ({});
        let found = false;

        for (const name in expandedGroups) {
            if (name === key) {
                found = true;
                continue;
            }
            next[name] = expandedGroups[name];
        }

        if (!found)
            next[key] = true;

        expandedGroups = next;
    }

    function clearGroup(key) {
        let group = null;

        for (let i = 0; i < groupedHistory.length; i++) {
            if (groupedHistory[i].key === key) {
                group = groupedHistory[i];
                break;
            }
        }

        if (!group)
            return;

        const items = group.notificationIds.slice();
        const ids = ({});
        for (let i = 0; i < items.length; i++) {
            const id = items[i];
            const item = notificationsRoot.notificationById(id);
            ids[id] = true;
            if (item && item.__persisted !== true && typeof item.dismiss === "function")
                item.dismiss();
        }

        history = history.filter(item => ids[item.id] !== true);

        if (expandedGroups[key] === true) {
            const next = ({});
            for (const name in expandedGroups) {
                if (name !== key)
                    next[name] = expandedGroups[name];
            }
            expandedGroups = next;
        }

        persistHistory();
    }

    property bool historyLoaded: false
    property bool saveDirty: false
    property bool clearPending: false
    property string pendingPayload: ""

    function trackedNotifications() {
        return notificationsRoot.notificationServer
            ? notificationsRoot.notificationServer.trackedNotifications.values
            : [];
    }

    function notificationById(id) {
        const cached = notificationsRoot.popupCache[id];
        if (cached && cached.id === id)
            return cached;

        const tracked = notificationsRoot.trackedNotifications();
        for (let i = 0; i < tracked.length; i++) {
            const item = tracked[i];
            if (item && item.id === id)
                return item;
        }

        // History also contains restored plain objects, which have no live
        // Notification behind them but still need to render in the center.
        for (let i = 0; i < history.length; i++) {
            const item = history[i];
            if (item && item.id === id)
                return item;
        }

        return null;
    }

    function refreshPopups() {
        const nextIds = [];
        const nextRows = [];

        for (let i = 0; i < popupIds.length; i++) {
            const id = popupIds[i];
            if (!notificationById(id))
                continue;
            nextIds.push(id);
            nextRows.push({ id: id });
        }

        popupIds = nextIds;

        let changed = nextRows.length !== popups.length;
        if (!changed) {
            for (let i = 0; i < nextRows.length; i++) {
                if (popups[i].id !== nextRows[i].id) {
                    changed = true;
                    break;
                }
            }
        }

        if (changed)
            popups = nextRows;

        const keep = ({});
        for (let i = 0; i < nextIds.length; i++)
            keep[String(nextIds[i])] = true;
        for (const key in popupCache) {
            if (keep[key] !== true)
                delete popupCache[key];
        }
    }

    function queuePopupRefresh() {
        if (popupRefreshQueued)
            return;

        popupRefreshQueued = true;
        Qt.callLater(() => {
            popupRefreshQueued = false;
            notificationsRoot.refreshPopups();
        });
    }

    function handleNotification(notification) {
        notification.tracked = true;
        notificationTimes[notification.id] = Date.now();
        history = [notification]
            .concat(history.filter(item => item.id !== notification.id));

        // Keep the in-session list bounded like the persisted list. Without
        // this, history only shrank when notifications were dismissed.
        if (history.length > maxPersisted)
            history = history.slice(0, maxPersisted);

        if (notification.lastGeneration)
            return;

        if (!NotificationState.centerOpen)
            NotificationState.unread += 1;

        if (!NotificationState.dnd && !NotificationState.centerOpen) {
            // Do not put the Notification QObject in the model. Cache it for
            // the popup delegate, which resolves the live object by id, and
            // update the model after the server has finished emitting this
            // notification.
            popupCache[notification.id] = notification;
            popupIds = [notification.id]
                .concat(popupIds.filter(id => id !== notification.id))
                .slice(0, 5);
            queuePopupRefresh();
        }

        persistHistory();
    }

    function removePopup(notificationOrId) {
        const id = (notificationOrId !== null && typeof notificationOrId === "object")
            ? notificationOrId.id
            : notificationOrId;
        if (id === undefined)
            return;

        popupIds = popupIds.filter(entry => entry !== id);
        popups = popups.filter(entry => entry.id !== id);
        delete popupCache[id];
    }

    function dismiss(notificationOrId) {
        const id = (notificationOrId !== null && typeof notificationOrId === "object")
            ? notificationOrId.id
            : notificationOrId;
        if (id === undefined)
            return;

        removePopup(id);

        // Delegates can hand back copies of the underlying notification
        // object, so match by id instead of object identity.
        let item = null;
        for (let i = 0; i < history.length; i++) {
            if (history[i].id === id) {
                item = history[i];
                break;
            }
        }

        history = history.filter(entry => entry.id !== id);

        if (item && item.__persisted !== true && typeof item.dismiss === "function")
            item.dismiss();

        persistHistory();
    }

    function pruneHistory() {
        const tracked = notificationsRoot.trackedNotifications();
        const before = history.length;
        history = history.filter(item => item.__persisted === true || tracked.indexOf(item) >= 0);
        if (history.length !== before)
            persistHistory();
    }

    function prunePopups() {
        const tracked = notificationsRoot.trackedNotifications();
        const alive = ({});
        for (let i = 0; i < tracked.length; i++) {
            if (tracked[i])
                alive[String(tracked[i].id)] = true;
        }

        const next = popupIds.filter(id => alive[String(id)] === true);
        if (next.length === popupIds.length)
            return;

        popupIds = next;
        queuePopupRefresh();
    }

    function clearAll() {
        const items = notificationsRoot.notificationServer
            ? notificationsRoot.notificationServer.trackedNotifications.values.slice()
            : [];
        popups = [];
        popupIds = [];
        popupCache = ({});
        history = [];
        notificationTimes = ({});
        for (let i = 0; i < items.length; i++)
            items[i].dismiss();
        NotificationState.unread = 0;
        clearHistory();
    }

    function serializedEntry(item) {
        const timestamp = notificationTimes[item.id] || Date.now();
        const urgency = Number(item.urgency);
        return {
            timestamp: timestamp,
            appName: String(item.appName || ""),
            summary: String(item.summary || ""),
            body: String(item.body || "").slice(0, notificationsRoot.maxBodyLength),
            appIcon: String(item.appIcon || ""),
            urgency: Number.isFinite(urgency) ? urgency : 1
        };
    }

    function persistedRecords() {
        return history.slice(0, maxPersisted).map(serializedEntry);
    }

    // Writes the same entry shape regardless of whether it came from this
    // session or a previous one. The encrypted file is only ever written by
    // the helper, never as plaintext.
    function persistHistory() {
        if (!persistHistoryAcrossReboots) {
            saveDirty = false;
            return;
        }

        if (!historyLoaded) {
            saveDirty = true;
            return;
        }

        if (historyClearer.running) {
            saveDirty = true;
            return;
        }

        if (historySaver.running) {
            saveDirty = true;
            return;
        }

        saveDirty = false;
        pendingPayload = JSON.stringify(persistedRecords());
        historySaver.stdinEnabled = true;
        historySaver.running = true;
    }

    // Clear unlinks the encrypted file instead of just writing an empty array,
    // so the old ciphertext is not left behind on disk.
    function clearHistory() {
        if (!historyLoaded) {
            clearPending = true;
            return;
        }

        if (historyClearer.running) {
            clearPending = false;
            return;
        }

        if (historySaver.running) {
            clearPending = true;
            return;
        }

        clearPending = false;
        historyClearer.running = true;
    }

    // Restored entries are plain objects with the same fields the cards read.
    // Actions are intentionally not restored: their DBus callbacks and object
    // paths are no longer valid after the notification server restarts.
    function restoreHistory(records) {
        if (!Array.isArray(records))
            records = [];

        const restored = [];
        for (let i = 0; i < records.length; i++) {
            const record = records[i];
            if (!record || typeof record !== "object")
                continue;

            const timestamp = Number(record.timestamp) || Date.now();
            const urgency = Number(record.urgency);
            const id = "stored:" + timestamp + ":" + i;
            notificationTimes[id] = timestamp;
            restored.push({
                id: id,
                appName: String(record.appName || ""),
                summary: String(record.summary || ""),
                body: String(record.body || ""),
                appIcon: String(record.appIcon || ""),
                urgency: Number.isFinite(urgency) ? urgency : 1,
                actions: [],
                __persisted: true
            });
        }

        const live = history.filter(item => item.__persisted !== true);
        const merged = live.concat(restored);
        merged.sort((a, b) => (notificationTimes[b.id] || 0) - (notificationTimes[a.id] || 0));
        history = merged.slice(0, maxPersisted);
        historyLoaded = true;

        if (clearPending)
            clearHistory();
        else if (saveDirty)
            persistHistory();
    }

    function timeFor(id) {
        notificationsRoot.timeTick;

        const timestamp = notificationTimes[id];
        if (!timestamp)
            return "";

        const seconds = Math.round((Date.now() - timestamp) / 1000);
        if (seconds < 60)
            return "now";

        const minutes = Math.round(seconds / 60);
        if (minutes < 60)
            return minutes + "m";

        const hours = Math.round(minutes / 60);
        if (hours < 24)
            return hours + "h";

        return Math.round(hours / 24) + "d";
    }

    // The actual daemon. Not instantiated when notifications are disabled, so
    // another daemon can own org.freedesktop.Notifications.
    readonly property var notificationServer: serverLoader.item

    LazyLoader {
        id: serverLoader
        active: notificationsRoot.notificationsEnabled

        NotificationServer {
            keepOnReload: true
            persistenceSupported: true
            bodySupported: true
            bodyMarkupSupported: false
            bodyHyperlinksSupported: false
            bodyImagesSupported: false
            actionsSupported: true
            actionIconsSupported: false
            imageSupported: false
            inlineReplySupported: false

            onNotification: notification => notificationsRoot.handleNotification(notification)
        }
    }

    Process {
        id: historyLoader

        running: notificationsRoot.notificationsEnabled
            && notificationsRoot.persistHistoryAcrossReboots
        command: [Config.notificationHistoryStore, "load"]
        stdout: StdioCollector {
            id: historyLoadOut
            waitForEnd: true
        }
        stderr: StdioCollector {
            id: historyLoadErr
            waitForEnd: true
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("qs-awesome: failed to load notification history:", historyLoadErr.text.trim());
                notificationsRoot.historyLoaded = true;
                if (notificationsRoot.clearPending)
                    notificationsRoot.clearHistory();
                else if (notificationsRoot.saveDirty)
                    notificationsRoot.persistHistory();
                return;
            }

            try {
                notificationsRoot.restoreHistory(JSON.parse(historyLoadOut.text || "[]"));
            } catch (e) {
                console.warn("qs-awesome: failed to parse notification history:", e);
                notificationsRoot.historyLoaded = true;
            }
        }
    }

    Process {
        id: historySaver

        command: [Config.notificationHistoryStore, "save"]
        stdinEnabled: true
        stderr: StdioCollector {
            id: historySaveErr
            waitForEnd: true
        }

        onStarted: {
            write(notificationsRoot.pendingPayload);
            notificationsRoot.pendingPayload = "";
            stdinEnabled = false;
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("qs-awesome: failed to save notification history:", historySaveErr.text.trim());

            if (notificationsRoot.clearPending)
                Qt.callLater(() => notificationsRoot.clearHistory());
            else if (notificationsRoot.saveDirty)
                Qt.callLater(() => notificationsRoot.persistHistory());
        }
    }

    Process {
        id: historyClearer

        command: [Config.notificationHistoryStore, "clear"]
        stderr: StdioCollector {
            id: historyClearErr
            waitForEnd: true
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("qs-awesome: failed to clear notification history:", historyClearErr.text.trim());

            if (notificationsRoot.clearPending)
                Qt.callLater(() => notificationsRoot.clearHistory());
            else if (notificationsRoot.saveDirty)
                Qt.callLater(() => notificationsRoot.persistHistory());
        }
    }

    Connections {
        target: NotificationState

        function onCenterOpenChanged() {
            if (NotificationState.centerOpen) {
                notificationsRoot.popups = [];
                notificationsRoot.popupIds = [];
                notificationsRoot.popupCache = ({});
            }
        }
    }

    Connections {
        target: notificationsRoot.notificationServer
            ? notificationsRoot.notificationServer.trackedNotifications
            : null

        function onValuesChanged() {
            notificationsRoot.pruneHistory();
            notificationsRoot.prunePopups();
        }
    }

    // Old: always ran even while the notification center was closed.
    // Timer {
    //     interval: 30000
    //     repeat: true
    //     running: true
    //     onTriggered: notificationsRoot.timeTick += 1
    // }

    // Only the notification center displays relative timestamps.
    Timer {
        interval: 30000
        repeat: true
        running: NotificationState.centerOpen
        onTriggered: notificationsRoot.timeTick += 1
    }

    // Popup notifications.
    LazyLoader {
        active: notificationsRoot.notificationsEnabled
            && notificationsRoot.popups.length > 0

        PanelWindow {
            anchors.top: true
            anchors.right: true
            margins.top: 12
            margins.right: 12
            exclusiveZone: 0

            implicitWidth: 350
            implicitHeight: popupColumn.implicitHeight
            color: "transparent"

            Column {
                id: popupColumn
                width: parent.width
                spacing: 8

                Repeater {
                    model: notificationsRoot.popups

                    delegate: NotificationPopup {
                        required property var modelData

                        width: popupColumn.width
                        notification: notificationsRoot.notificationById(modelData.id)

                        // Use urgency-based timeouts instead of libnotify's
                        // requested timeout. Low = 3s, normal = 6s, critical
                        // stays until dismissed. Comment this line out to
                        // honor libnotify's timeout instead.
                        overrideTimeout: true

                        onClosed: notificationsRoot.removePopup(modelData.id)
                    }
                }
            }
        }
    }

    // Notification center: notification history on top and calendar below it.
    // The reserved button rows at the bottom are commented out below. Escape
    // or a click outside the panel closes it.
    LazyLoader {
        active: NotificationState.centerOpen

        PanelWindow {
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusiveZone: 0
            color: "transparent"

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MouseArea {
                anchors.fill: parent
                onClicked: NotificationState.centerOpen = false
            }

            Rectangle {
                id: centerPanel

                readonly property int bottomGap: Math.max(Common.gapsOut, Common.barHeight)
                readonly property int topGap: Common.gapsOut

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.topMargin: topGap
                anchors.bottomMargin: bottomGap
                anchors.rightMargin: 12

                width: 380

                color: Colors.bg
                border.width: 1
                border.color: Colors.border
                focus: true

                Keys.onEscapePressed: NotificationState.centerOpen = false

                // Consume clicks inside the panel so they do not reach the
                // click-outside area behind it.
                MouseArea {
                    anchors.fill: parent
                    onClicked: {}
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            Layout.fillWidth: true
                            text: notificationsRoot.notificationsEnabled
                                ? "NOTIFICATIONS"
                                : "CALENDAR"
                            color: Colors.fg
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                            font.bold: true
                        }

                        Rectangle {
                            visible: notificationsRoot.notificationsEnabled
                            implicitWidth: dndText.implicitWidth + 14
                            implicitHeight: 22
                            color: NotificationState.dnd
                                ? Colors.accentColor
                                : dndArea.containsMouse
                                    ? Qt.lighter(Colors.bg, 1.15)
                                    : Colors.bg
                            border.width: 1
                            border.color: NotificationState.dnd
                                ? Colors.accentColor
                                : Colors.border

                            Text {
                                id: dndText
                                anchors.centerIn: parent
                                text: "DND"
                                color: NotificationState.dnd ? Colors.bg : Colors.fg
                                font.family: Config.fontMono
                                font.pointSize: Config.fontSize
                                font.bold: NotificationState.dnd
                            }

                            MouseArea {
                                id: dndArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationState.dnd = !NotificationState.dnd
                            }
                        }

                        Rectangle {
                            visible: notificationsRoot.notificationsEnabled
                            implicitWidth: clearText.implicitWidth + 14
                            implicitHeight: 22
                            color: clearArea.containsMouse
                                ? Qt.lighter(Colors.bg, 1.15)
                                : Colors.bg
                            border.width: 1
                            border.color: Colors.border

                            Text {
                                id: clearText
                                anchors.centerIn: parent
                                text: "CLEAR"
                                color: Colors.fg
                                font.family: Config.fontMono
                                font.pointSize: Config.fontSize
                            }

                            MouseArea {
                                id: clearArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: notificationsRoot.clearAll()
                            }
                        }

                        Text {
                            visible: notificationsRoot.notificationsEnabled
                            text: notificationsRoot.history.length + " ITEMS"
                            color: Colors.fg
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                        }
                    }

                    Rectangle {
                        visible: notificationsRoot.notificationsEnabled
                        Layout.fillWidth: true
                        height: 1
                        color: Colors.border
                    }

                    Item {
                        visible: notificationsRoot.notificationsEnabled
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Flickable {
                            id: historyFlick
                            anchors.fill: parent
                            contentWidth: width
                            contentHeight: historyColumn.implicitHeight
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds

                            Column {
                                id: historyColumn
                                width: historyFlick.width
                                spacing: 6

                                Repeater {
                                    model: notificationsRoot.groupedHistory

                                    delegate: Column {
                                        required property var modelData

                                        width: historyColumn.width
                                        spacing: 6

                                        NotificationCard {
                                            width: parent.width
                                            notification: notificationsRoot.notificationById(modelData.notificationId)
                                            stackCount: modelData.count
                                            expanded: notificationsRoot.isGroupExpanded(modelData.key)
                                            groupHeaderOnly: modelData.count > 1
                                                && notificationsRoot.isGroupExpanded(modelData.key)
                                            time: notificationsRoot.timeFor(modelData.notificationId)

                                            onToggleExpanded: notificationsRoot.toggleGroup(modelData.key)
                                            onClearGroupRequested: notificationsRoot.clearGroup(modelData.key)
                                            onDismissed: notificationsRoot.dismiss(modelData.notificationId)
                                            onClosed: notificationsRoot.dismiss(modelData.notificationId)
                                        }

                                        Repeater {
                                            model: modelData.count > 1
                                                && notificationsRoot.isGroupExpanded(modelData.key)
                                                ? modelData.notificationIds
                                                : []

                                            delegate: Item {
                                                required property var modelData

                                                readonly property int indent: 18

                                                width: historyColumn.width
                                                height: childCard.implicitHeight

                                                // Vertical guide connecting the expanded
                                                // notifications to their group card.
                                                Rectangle {
                                                    x: 8
                                                    y: -6
                                                    width: 1
                                                    height: parent.height + 6
                                                    color: Colors.border
                                                }

                                                NotificationCard {
                                                    id: childCard

                                                    x: parent.indent
                                                    width: parent.width - parent.indent
                                                    notification: notificationsRoot.notificationById(modelData)
                                                    time: notificationsRoot.timeFor(modelData)

                                                    onDismissed: notificationsRoot.dismiss(modelData)
                                                    onClosed: notificationsRoot.dismiss(modelData)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: notificationsRoot.history.length === 0
                            text: "NO NOTIFICATIONS"
                            color: Colors.fg
                            font.family: Config.fontMono
                            font.pointSize: Config.fontSize
                        }
                    }

                    Rectangle {
                        visible: notificationsRoot.notificationsEnabled
                        Layout.fillWidth: true
                        height: 1
                        color: Colors.border
                    }

                    CalendarPanel {
                        Layout.fillWidth: true
                        onCloseRequested: NotificationState.centerOpen = false
                    }

                    // Reserved for future action buttons: two empty rows.
                    // ColumnLayout {
                    //     Layout.fillWidth: true
                    //     Layout.fillHeight: false
                    //     Layout.preferredHeight: 56
                    //     Layout.minimumHeight: 56
                    //     Layout.maximumHeight: 56
                    //     spacing: 2
                    //
                    //     RowLayout {
                    //         Layout.fillWidth: true
                    //         Layout.fillHeight: true
                    //         spacing: 2
                    //     }
                    //
                    //     RowLayout {
                    //         Layout.fillWidth: true
                    //         Layout.fillHeight: true
                    //         spacing: 2
                    //     }
                    // }
                }
            }
        }
    }

    // IPC control for the notification center / calendar panel.
    IpcHandler {
        target: "notifications"

        function toggle() {
            NotificationState.centerOpen = !NotificationState.centerOpen;
        }

        function open() {
            NotificationState.centerOpen = true;
        }

        function close() {
            NotificationState.centerOpen = false;
        }
    }
}
