import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.shared

RecessedPanel {
    id: root

    Layout.alignment: Qt.AlignVCenter
    implicitWidth: 164
    implicitHeight: 46

    property bool hovered: false
    property string ipAddress: ""
    property string defaultInterface: ""

    property real lastRx: -1
    property real lastTx: -1
    property real lastTime: 0
    property real rxRate: 0
    property real txRate: 0

    readonly property var networkDevice: {
        const devices = Networking.devices.values;

        // Follow the interface that actually carries the system's default
        // route. This makes the module switch between Ethernet and Wi-Fi
        // according to the kernel's routing decision instead of hardcoding
        // a preference.
        if (defaultInterface.length > 0) {
            for (let i = 0; i < devices.length; i++) {
                if (devices[i].name === defaultInterface)
                    return devices[i];
            }

            return null;
        }

        let fallback = null;

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].type === DeviceType.Wired && devices[i].connected)
                return devices[i];
        }

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].connected)
                return devices[i];
        }

        for (let i = 0; i < devices.length; i++) {
            if (devices[i].type !== DeviceType.None) {
                fallback = devices[i];
                break;
            }
        }

        return fallback;
    }

    readonly property bool hasDefaultRoute: defaultInterface.length > 0
    readonly property bool isWifi: networkDevice !== null && networkDevice.type === DeviceType.Wifi
    readonly property bool isWired: networkDevice !== null && networkDevice.type === DeviceType.Wired
    readonly property bool connected: hasDefaultRoute ? true : (networkDevice?.connected ?? false)
    readonly property string interfaceName: hasDefaultRoute
        ? defaultInterface
        : (networkDevice?.name ?? "")

    readonly property var wifiNetwork: {
        if (!isWifi)
            return null;

        const networks = networkDevice.networks.values;
        for (let i = 0; i < networks.length; i++) {
            if (networks[i].connected)
                return networks[i];
        }

        return null;
    }

    readonly property int signalPercent: Math.round(Math.max(0, Math.min(1, wifiNetwork?.signalStrength ?? 0)) * 100)
    readonly property int linkSpeed: networkDevice?.linkSpeed ?? 0

    readonly property string typeLabel: networkDevice === null
        ? "NET"
        : isWifi ? "WIFI" : isWired ? "ETH" : "NET"

    readonly property string connectionName: {
        if (!connected)
            return "offline";
        if (isWifi)
            return wifiNetwork?.name ?? "hidden network";
        return interfaceName.length > 0 ? interfaceName : "connected";
    }

    readonly property string detailText: {
        if (!connected)
            return "--";
        if (isWifi)
            return signalPercent + "%";
        if (isWired)
            return linkSpeed > 0 ? linkSpeed + "M" : "LINK";
        return hasDefaultRoute ? "DEFAULT" : "--";
    }

    color: hovered ? Qt.lighter(Colors.panelRecess, 1.06) : Colors.panelRecess

    onInterfaceNameChanged: {
        ipAddress = "";
        lastRx = -1;
        lastTx = -1;
        lastTime = 0;
        rxRate = 0;
        txRate = 0;
        ipProcess.running = true;
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: defaultRouteProcess.running = true
    }

    Process {
        id: defaultRouteProcess

        command: ["sh", "-c", "ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i ~ /^dev$/) {print $(i+1); exit}}'"]

        stdout: StdioCollector {
            onStreamFinished: root.defaultInterface = text.trim()
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: {
            if (root.interfaceName.length > 0)
                ipProcess.running = true;
        }
    }

    Process {
        id: ipProcess

        command: root.interfaceName.length > 0
            ? ["sh", "-c", "ip -4 -o addr show dev " + root.interfaceName + " 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -1"]
            : ["sh", "-c", "echo"]

        stdout: StdioCollector {
            onStreamFinished: root.ipAddress = text.trim()
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: netDev.reload()
    }

    FileView {
        id: netDev
        path: "/proc/net/dev"

        onLoaded: {
            if (root.interfaceName.length === 0)
                return;

            const lines = text().split("\n");
            for (let i = 0; i < lines.length; i++) {
                const line = lines[i].trim();
                const separator = line.indexOf(":");
                if (separator < 0)
                    continue;

                if (line.slice(0, separator).trim() !== root.interfaceName)
                    continue;

                const values = line.slice(separator + 1).trim().split(/\s+/);
                if (values.length < 9)
                    return;

                const rx = parseInt(values[0], 10) || 0;
                const tx = parseInt(values[8], 10) || 0;
                const now = Date.now();

                if (root.lastRx >= 0 && root.lastTx >= 0 && root.lastTime > 0) {
                    const elapsed = (now - root.lastTime) / 1000;
                    if (elapsed > 0) {
                        root.rxRate = Math.max(0, (rx - root.lastRx) / elapsed);
                        root.txRate = Math.max(0, (tx - root.lastTx) / elapsed);
                    }
                }

                root.lastRx = rx;
                root.lastTx = tx;
                root.lastTime = now;
                return;
            }
        }
    }

    function formatRate(bytes) {
        if (!isFinite(bytes) || bytes <= 0)
            return "0B";
        if (bytes < 1024)
            return Math.round(bytes) + "B";
        if (bytes < 1024 * 1024)
            return Math.round(bytes / 1024) + "K";
        return (bytes / 1024 / 1024).toFixed(1) + "M";
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 12
        spacing: 1

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                text: root.typeLabel
                color: root.connected ? Colors.panelLight : Colors.secondHandColor
                font.family: Typography.family
                font.pointSize: Typography.body
                font.bold: true
            }

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.connectionName
                color: root.connected ? Colors.textColor : Colors.secondHandColor
                font.family: Typography.family
                font.pointSize: Typography.body
                font.bold: root.connected
                elide: Text.ElideRight
            }

            Text {
                text: root.detailText
                color: root.connected ? Colors.accentColor : Colors.secondHandColor
                font.family: Typography.family
                font.pointSize: Typography.body
                font.bold: true
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: root.connected
                    ? (root.ipAddress.length > 0 ? root.ipAddress : "no ip")
                    : "--"
                color: root.connected ? Colors.textColor : Colors.secondHandColor
                font.family: Typography.family
                font.pointSize: Typography.body
                elide: Text.ElideRight
            }

            Text {
                text: root.connected
                    ? "↓" + root.formatRate(root.rxRate) + " ↑" + root.formatRate(root.txRate)
                    : "--"
                color: root.connected ? Colors.accentColor : Colors.secondHandColor
                font.family: Typography.family
                font.pointSize: Typography.body
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: root.hovered = true
        onExited: root.hovered = false

        onClicked: {
            Quickshell.execDetached(["sh", "-c",
                "if command -v nm-connection-editor >/dev/null 2>&1; then exec nm-connection-editor; " +
                "elif command -v foot >/dev/null 2>&1; then exec foot -e nmtui; " +
                "elif command -v alacritty >/dev/null 2>&1; then exec alacritty -e nmtui; " +
                "elif command -v kitty >/dev/null 2>&1; then exec kitty nmtui; " +
                "else exec xterm -e nmtui; fi"
            ]);
        }
    }
}
