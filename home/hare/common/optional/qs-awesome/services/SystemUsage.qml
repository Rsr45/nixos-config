pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // ───────── CPU ─────────
    property real cpuPerc: 0.0      // 0.0 – 1.0
    property real cpuTemp: 0.0

    property real lastCpuIdle: 0
    property real lastCpuTotal: 0

    // ───────── MEMORY ─────────
    property real memUsed: 0
    property real memTotal: 1
    readonly property real memPerc: memTotal > 0 ? memUsed / memTotal : 0

    // ───────── STORAGE ─────────
    property real storageUsed: 0
    property real storageTotal: 1
    property real storageFree: 0
    property real storagePerc: 0
    // readonly property real storagePerc: storageTotal > 0 ? storageUsed / storageTotal : 0

    // ───────── GPU ─────────
    property string gpuType: "NONE"  // NONE | GENERIC | NVIDIA
    property real gpuPerc: 0.0
    property real gpuTemp: 0.0
    property real gpuVramUsed: 0    // MiB
    property real gpuVramTotal: 0   // MiB

    // ───────── SYSFS PATHS (discovered once) ─────────
    property string cpuTempPath: ""
    property string gpuDevicePath: ""
    property string gpuTempPath: ""

    // ───────── REF COUNT ─────────
    property int refCount: 0

    // ───────── POLL TIMER ─────────
    // Old timer: polled every 3s and spawned sensors/dysk/jq/GPU shell.
    // Timer {
    //     interval: 3000
    //     repeat: true
    //     running: root.refCount > 0
    //     triggeredOnStart: true
    //     onTriggered: {
    //         stat.reload();
    //         meminfo.reload();
    //         storage.running = true;
    //         gpuUsage.running = true;
    //         sensors.running = true;
    //     }
    // }

    Timer {
        interval: 10000
        repeat: true
        running: root.refCount > 0
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            storage.running = true;

            // Old: spawned a shell process every tick.
            // gpuUsage.running = true;

            if (root.gpuType === "GENERIC") {
                if (root.gpuDevicePath.length > 0) {
                    gpuBusy.reload();
                    gpuVramUsed.reload();
                    gpuVramTotal.reload();
                }
                if (root.gpuTempPath.length > 0)
                    gpuTemp.reload();
            } else if (root.gpuType === "NVIDIA") {
                nvidiaUsage.running = true;
            }

            // Old: spawned `sensors` every tick.
            // sensors.running = true;

            if (root.cpuTempPath.length > 0)
                cpuTemp.reload();
        }
    }

    // ───────── CPU USAGE ─────────
    FileView {
        id: stat
        path: "/proc/stat"

        onLoaded: {
            const m = text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/);
            if (!m)
                return;
            const nums = m.slice(1).map(n => parseInt(n, 10));
            const idle = nums[3] + nums[4];
            const total = nums.reduce((a, b) => a + b, 0);

            const totalDiff = total - root.lastCpuTotal;
            const idleDiff = idle - root.lastCpuIdle;

            root.cpuPerc = totalDiff > 0 ? (1 - idleDiff / totalDiff) : 0;

            root.lastCpuIdle = idle;
            root.lastCpuTotal = total;
        }
    }

    // ───────── MEMORY ─────────
    FileView {
        id: meminfo
        path: "/proc/meminfo"

        onLoaded: {
            const data = text();
            const total = data.match(/MemTotal:\s+(\d+)/);
            const avail = data.match(/MemAvailable:\s+(\d+)/);

            if (total && avail) {
                root.memTotal = parseInt(total[1], 10);
                root.memUsed = root.memTotal - parseInt(avail[1], 10);
            }
        }
    }

    // ───────── STORAGE ─────────
    // Old: spawned `dysk` and `jq` (two processes) every poll.
    // Process {
    //     id: storage
    //
    //     command: [
    //         "sh", "-c",
    //         "dysk -u binary -f 'disk <> remov' -j | jq -r '.[0].stats.used, .[0].stats.available, .[0].stats.size, .[0].stats.\"used-percent\"'"
    //     ]
    //
    //     stdout: StdioCollector {
    //         onStreamFinished: {
    //             const parts = text.trim().split(/\s+/)
    //
    //             function toNum(v) {
    //                 return parseFloat(v) || 0
    //             }
    //
    //             root.storageUsed = toNum(parts[0])
    //             root.storageFree = toNum(parts[1])
    //             root.storageTotal = toNum(parts[2])
    //         root.storagePerc = parseFloat(parts[3]) / 100
    //         }
    //     }
    // }
    Process {
        id: storage

        // Single coreutils process instead of dysk+jq.
        command: ["df", "-k", "--output=used,avail,size,pcent", "/"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                const parts = (lines[lines.length - 1] || "").trim().split(/\s+/);

                function toGiB(value) {
                    return (parseFloat(value) || 0) / 1048576;
                }

                root.storageUsed = toGiB(parts[0]);
                root.storageFree = toGiB(parts[1]);
                root.storageTotal = toGiB(parts[2]);
                root.storagePerc = (parseFloat(parts[3]) || 0) / 100;
            }
        }
    }
    // Process {
    //     id: storage
    //     command: ["sh", "-c", "df -k | awk '$1 ~ /^\\/dev\\// {u+=$3; a+=$4} END {print u, u+a}'"]
    //
    //     stdout: StdioCollector {
    //         onStreamFinished: {
    //             const parts = text.trim().split(/\s+/);
    //             if (parts.length === 2) {
    //                 root.storageUsed = parseInt(parts[0], 10);
    //                 root.storageTotal = parseInt(parts[1], 10);
    //             }
    //         }
    //     }
    // }

    // ───────── GPU TYPE DETECT ─────────
    Process {
        id: gpuDetect
        running: true
        command: ["sh", "-c", "if command -v nvidia-smi >/dev/null; then echo NVIDIA; \
             elif ls /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | grep -q .; then echo GENERIC; \
             else echo NONE; fi"]

        stdout: StdioCollector {
            onStreamFinished: root.gpuType = text.trim()
        }
    }

    onGpuTypeChanged: {
        if (root.gpuType === "GENERIC") {
            if (root.gpuDevicePath.length > 0) {
                gpuBusy.reload();
                gpuVramUsed.reload();
                gpuVramTotal.reload();
            }
            if (root.gpuTempPath.length > 0)
                gpuTemp.reload();
        } else if (root.gpuType === "NVIDIA") {
            nvidiaUsage.running = true;
        } else {
            root.gpuPerc = 0;
            root.gpuTemp = 0;
            root.gpuVramUsed = 0;
            root.gpuVramTotal = 0;
        }
    }

    // ───────── GPU SYSFS PATH DETECT ─────────
    Process {
        id: gpuPathDetect
        running: true
        command: ["sh", "-c",
            "dev=; temp=; "
            + "for d in /sys/class/drm/card*/device; do "
            + "[ -f \"$d/gpu_busy_percent\" ] || continue; "
            + "dev=\"$d\"; "
            + "for h in \"$d\"/hwmon/hwmon*/temp1_input; do "
            + "[ -f \"$h\" ] && temp=\"$h\" && break; "
            + "done; "
            + "break; "
            + "done; "
            + "printf '%s|%s' \"$dev\" \"$temp\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split("|");
                root.gpuDevicePath = parts[0] || "";
                root.gpuTempPath = parts[1] || "";
            }
        }
    }

    // ───────── GPU USAGE (sysfs) ─────────
    // Old: spawned a shell process every tick.
    // Process {
    //     id: gpuUsage
    //
    //     command: {
    //         if (root.gpuType === "GENERIC") {
    //             // Output: usage%, temp°C, vram used MiB, vram total MiB
    //             return ["sh", "-c",
    //                 "for d in /sys/class/drm/card*/device; do "
    //                 + "[ -f \"$d/gpu_busy_percent\" ] || continue; "
    //                 + "busy=$(cat \"$d/gpu_busy_percent\"); "
    //                 + "used=$(cat \"$d/mem_info_vram_used\" 2>/dev/null || echo 0); "
    //                 + "total=$(cat \"$d/mem_info_vram_total\" 2>/dev/null || echo 0); "
    //                 + "temp=0; "
    //                 + "for h in \"$d\"/hwmon/hwmon*/temp1_input; do "
    //                 + "[ -f \"$h\" ] && temp=$(cat \"$h\") && break; "
    //                 + "done; "
    //                 + "echo \"$busy,$((temp / 1000)),$((used / 1048576)),$((total / 1048576))\"; "
    //                 + "break; "
    //                 + "done"
    //             ];
    //         } else if (root.gpuType === "NVIDIA") {
    //             return ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total", "--format=csv,noheader,nounits"];
    //         } else {
    //             return ["echo"];
    //         }
    //     }
    //
    //     stdout: StdioCollector {
    //         onStreamFinished: {
    //             const parts = text.trim().split(",").map(v => parseFloat(v));
    //
    //             if (root.gpuType === "GENERIC" || root.gpuType === "NVIDIA") {
    //                 if (parts.length >= 4 && !isNaN(parts[0])) {
    //                     root.gpuPerc = parts[0] / 100;
    //                     root.gpuTemp = parts[1] || 0;
    //                     root.gpuVramUsed = parts[2] || 0;
    //                     root.gpuVramTotal = parts[3] || 0;
    //                 }
    //             } else {
    //                 root.gpuPerc = 0;
    //                 root.gpuTemp = 0;
    //                 root.gpuVramUsed = 0;
    //                 root.gpuVramTotal = 0;
    //             }
    //         }
    //     }
    // }

    FileView {
        id: gpuBusy
        path: root.gpuDevicePath.length > 0
            ? root.gpuDevicePath + "/gpu_busy_percent"
            : "/proc/version"

        onLoaded: root.gpuPerc = (parseFloat(text()) || 0) / 100
    }

    FileView {
        id: gpuVramUsed
        path: root.gpuDevicePath.length > 0
            ? root.gpuDevicePath + "/mem_info_vram_used"
            : "/proc/version"

        onLoaded: root.gpuVramUsed = (parseFloat(text()) || 0) / 1048576
    }

    FileView {
        id: gpuVramTotal
        path: root.gpuDevicePath.length > 0
            ? root.gpuDevicePath + "/mem_info_vram_total"
            : "/proc/version"

        onLoaded: root.gpuVramTotal = (parseFloat(text()) || 0) / 1048576
    }

    FileView {
        id: gpuTemp
        path: root.gpuTempPath.length > 0 ? root.gpuTempPath : "/proc/version"

        onLoaded: {
            const value = parseFloat(text());
            if (!isNaN(value))
                root.gpuTemp = value / 1000;
        }
    }

    onGpuDevicePathChanged: {
        if (root.gpuDevicePath.length > 0) {
            gpuBusy.reload();
            gpuVramUsed.reload();
            gpuVramTotal.reload();
        }
    }

    onGpuTempPathChanged: {
        if (root.gpuTempPath.length > 0)
            gpuTemp.reload();
    }

    // NVIDIA still needs nvidia-smi, but only when an NVIDIA GPU is present.
    Process {
        id: nvidiaUsage

        command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total", "--format=csv,noheader,nounits"]

        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(",").map(v => parseFloat(v));

                if (parts.length >= 4 && !isNaN(parts[0])) {
                    root.gpuPerc = parts[0] / 100;
                    root.gpuTemp = parts[1] || 0;
                    root.gpuVramUsed = parts[2] || 0;
                    root.gpuVramTotal = parts[3] || 0;
                }
            }
        }
    }

    // ───────── CPU TEMPERATURE PATH DETECT ─────────
    Process {
        id: cpuTempDetect
        running: true
        command: ["sh", "-c",
            "for d in /sys/class/hwmon/hwmon*; do "
            + "n=$(cat \"$d/name\" 2>/dev/null); "
            + "case \"$n\" in k10temp|coretemp|zenpower) ;; *) continue ;; esac; "
            + "pick=; "
            + "for f in \"$d\"/temp*_input; do "
            + "[ -f \"$f\" ] || continue; "
            + "l=$(cat \"${f%_input}_label\" 2>/dev/null); "
            + "case \"$l\" in *Tdie*|*'Package id'*) printf '%s' \"$f\"; exit 0 ;; esac; "
            + "[ -z \"$pick\" ] && pick=\"$f\"; "
            + "done; "
            + "[ -n \"$pick\" ] && { printf '%s' \"$pick\"; exit 0; }; "
            + "done"
        ]

        stdout: StdioCollector {
            onStreamFinished: root.cpuTempPath = text.trim()
        }
    }

    FileView {
        id: cpuTemp
        path: root.cpuTempPath.length > 0 ? root.cpuTempPath : "/proc/version"

        onLoaded: {
            const value = parseFloat(text());
            if (!isNaN(value))
                root.cpuTemp = value / 1000;
        }
    }

    onCpuTempPathChanged: {
        if (root.cpuTempPath.length > 0)
            cpuTemp.reload();
    }

    // ───────── TEMPERATURES ─────────
    // Old: spawned `sensors` every tick.
    // Process {
    //     id: sensors
    //     command: ["sensors"]
    //     environment: ({
    //             LANG: "C",
    //             LC_ALL: "C"
    //         })
    //
    //     stdout: StdioCollector {
    //         onStreamFinished: {
    //             const cpu = text.match(/(?:Tdie|Package id \d+):\s+\+?([0-9.]+)/);
    //             if (cpu)
    //                 root.cpuTemp = parseFloat(cpu[1]);
    //         }
    //     }
    // }
}
