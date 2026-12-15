import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.shared

RecessedPanel {
    id: root

    Layout.alignment: Qt.AlignVCenter
    implicitWidth: 200
    implicitHeight: 46

    // ── CPU ──
    property real cpuPerc: 0
    property real cpuTemp: 0
    property real lastCpuIdle: 0
    property real lastCpuTotal: 0

    // ── Memory ──
    property real memPerc: 0
    property real swapPerc: 0
    property bool hasSwap: false

    // ── Storage ──
    property real storagePerc: 0

    // ── GPU ──
    property string gpuType: "NONE"
    property real gpuPerc: 0
    property real gpuTemp: 0

    readonly property int cpuPercent: Math.round(Math.max(0, Math.min(1, cpuPerc)) * 100)
    readonly property int gpuPercent: Math.round(Math.max(0, Math.min(1, gpuPerc)) * 100)
    readonly property int ramPercent: Math.round(Math.max(0, Math.min(1, memPerc)) * 100)
    readonly property int swapPercent: Math.round(Math.max(0, Math.min(1, swapPerc)) * 100)
    readonly property int diskPercent: Math.round(Math.max(0, Math.min(1, storagePerc)) * 100)

    // Fast-changing load values.
    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: {
            stat.reload();
            meminfo.reload();
            gpuUsage.running = true;
        }
    }

    // Slower probes: temperatures and disk.
    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: {
            cpuTempProc.running = true;
            storage.running = true;
        }
    }

    FileView {
        id: stat
        path: "/proc/stat"

        onLoaded: {
            const match = text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/);
            if (!match)
                return;

            const values = match.slice(1).map(value => parseInt(value, 10));
            const idle = values[3] + values[4];
            const total = values.reduce((sum, value) => sum + value, 0);
            const totalDiff = total - root.lastCpuTotal;
            const idleDiff = idle - root.lastCpuIdle;

            root.cpuPerc = totalDiff > 0 ? 1 - idleDiff / totalDiff : 0;
            root.lastCpuIdle = idle;
            root.lastCpuTotal = total;
        }
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"

        onLoaded: {
            const data = text();
            const total = data.match(/MemTotal:\s+(\d+)/);
            const available = data.match(/MemAvailable:\s+(\d+)/);
            const swapTotal = data.match(/SwapTotal:\s+(\d+)/);
            const swapFree = data.match(/SwapFree:\s+(\d+)/);

            if (total && available) {
                const totalKb = parseInt(total[1], 10);
                root.memPerc = totalKb > 0
                    ? (totalKb - parseInt(available[1], 10)) / totalKb
                    : 0;
            }

            if (swapTotal && swapFree) {
                const totalKb = parseInt(swapTotal[1], 10);
                root.hasSwap = totalKb > 0;
                root.swapPerc = root.hasSwap
                    ? (totalKb - parseInt(swapFree[1], 10)) / totalKb
                    : 0;
            }
        }
    }

    Process {
        id: storage
        command: ["sh", "-c", "df -k | awk '$1 ~ /^\\/dev\\// {u+=$3; a+=$4} END {print u, u+a}'"]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/);
                if (parts.length === 2) {
                    const used = parseInt(parts[0], 10);
                    const total = parseInt(parts[1], 10);
                    root.storagePerc = total > 0 ? used / total : 0;
                }
            }
        }
    }

    Process {
        id: gpuDetect
        running: true
        command: ["sh", "-c", "if command -v nvidia-smi >/dev/null 2>&1; then echo NVIDIA; elif ls /sys/class/drm/card*/device/gpu_busy_percent >/dev/null 2>&1; then echo GENERIC; else echo NONE; fi"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.gpuType = text.trim();
                gpuUsage.running = true;
            }
        }
    }

    Process {
        id: gpuUsage

        command: {
            if (root.gpuType === "NVIDIA") {
                return ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"];
            } else if (root.gpuType === "GENERIC") {
                return ["sh", "-c", "u=$(cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -1); t=$(cat /sys/class/drm/card*/device/hwmon/hwmon*/temp1_input 2>/dev/null | head -1); echo ${u:-0} ${t:-0}"];
            }
            return ["sh", "-c", "echo 0 0"];
        }

        stdout: StdioCollector {
            onStreamFinished: {
                if (root.gpuType === "NVIDIA") {
                    const parts = text.trim().split(",");
                    root.gpuPerc = (parseInt(parts[0], 10) || 0) / 100;
                    root.gpuTemp = parseInt(parts[1], 10) || 0;
                } else if (root.gpuType === "GENERIC") {
                    const parts = text.trim().split(/\s+/);
                    root.gpuPerc = (parseInt(parts[0], 10) || 0) / 100;
                    root.gpuTemp = (parseInt(parts[1], 10) || 0) / 1000;
                } else {
                    root.gpuPerc = 0;
                    root.gpuTemp = 0;
                }
            }
        }
    }

    Process {
        id: cpuTempProc
        command: ["sensors"]
        environment: ({
                LANG: "C",
                LC_ALL: "C"
            })

        stdout: StdioCollector {
            onStreamFinished: {
                const data = text;
                const tdie = data.match(/Tdie:\s+\+?([0-9.]+)/);
                const pkg = data.match(/Package id \d+:\s+\+?([0-9.]+)/);
                const tctl = data.match(/Tctl:\s+\+?([0-9.]+)/);
                const value = tdie ? tdie[1] : (pkg ? pkg[1] : (tctl ? tctl[1] : ""));

                if (value !== "")
                    root.cpuTemp = parseFloat(value);
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 12
        spacing: 1

        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            ResourceMetric {
                Layout.fillWidth: true
                label: "CPU"
                value: root.cpuPercent + "%"
                detail: root.cpuTemp > 0 ? Math.round(root.cpuTemp) + "°" : ""
                warn: root.cpuPerc >= 0.8
            }

            ResourceMetric {
                Layout.fillWidth: true
                label: "GPU"
                value: root.gpuType === "NONE" ? "--" : root.gpuPercent + "%"
                detail: root.gpuType !== "NONE" && root.gpuTemp > 0 ? Math.round(root.gpuTemp) + "°" : ""
                warn: root.gpuType !== "NONE" && root.gpuPerc >= 0.8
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

        RowLayout {
            Layout.fillWidth: true
            spacing: 0

            ResourceMetric {
                Layout.fillWidth: true
                label: "RAM"
                value: root.ramPercent + "%"
                warn: root.memPerc >= 0.8
            }

            ResourceMetric {
                Layout.fillWidth: true
                label: "SWP"
                value: root.hasSwap ? root.swapPercent + "%" : "--"
                warn: root.hasSwap && root.swapPerc >= 0.8
            }

            ResourceMetric {
                Layout.fillWidth: true
                label: "DSK"
                value: root.diskPercent + "%"
                warn: root.storagePerc >= 0.8
            }
        }
    }
}
