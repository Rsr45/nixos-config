import QtQuick

Item {
    id: root

    implicitWidth: 80
    implicitHeight: implicitWidth

    property color faceColor: "transparent"
    property color tickColor: "#ffffff"
    property color dotMarkerColor: "#0000ff"
    property color hourHandColor: "#e6e6e6"
    property color minuteHandColor: "#f0f0f0"
    property color secondHandColor: "#d94a4a"
    property color backgroundColor: "#2a2d34"
    property color innerBorderColor: "#3f4550"
    property real innerBorderWidth: Math.max(1, diameter * 0.02)
    property int updateInterval: 50

    readonly property real diameter: Math.min(width, height)
    readonly property real frameInset: Math.max(1, innerBorderWidth)
    readonly property real radius: diameter / 2 - frameInset
    readonly property real lineMarkerWidth: Math.max(2, radius * 0.055)

    onWidthChanged: clockCanvas.requestPaint()
    onHeightChanged: clockCanvas.requestPaint()

    Canvas {
        id: clockCanvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const r = root.radius;
            if (r <= 0)
                return;

            const now = new Date();
            const seconds = now.getSeconds() + now.getMilliseconds() / 1000;
            const minutes = now.getMinutes() + seconds / 60;
            const hours = (now.getHours() % 12) + minutes / 60;

            ctx.save();
            ctx.translate(width / 2, height / 2);

            // Flat face with a single-pixel border.
            ctx.beginPath();
            ctx.arc(0, 0, r, 0, Math.PI * 2);
            ctx.fillStyle = root.backgroundColor;
            ctx.fill();
            ctx.lineWidth = 1;
            ctx.strokeStyle = root.innerBorderColor;
            ctx.stroke();

            // Hour markers only: long ticks at 12/3/6/9, dots elsewhere.
            const outer = r - Math.max(2, r * 0.05);
            for (let i = 0; i < 12; i++) {
                const angle = i * Math.PI / 6;

                if (i % 3 === 0) {
                    ctx.save();
                    ctx.rotate(angle);

                    const halfWidth = root.lineMarkerWidth / 2;
                    const inner = outer - r * 0.28;

                    ctx.beginPath();
                    ctx.rect(-halfWidth, -outer, halfWidth * 2, outer - inner);
                    ctx.fillStyle = root.tickColor;
                    ctx.fill();

                    ctx.restore();
                } else {
                    const dotDistance = outer - r * 0.12;
                    const dotRadius = Math.max(1.5, r * 0.035);
                    const x = Math.sin(angle) * dotDistance;
                    const y = -Math.cos(angle) * dotDistance;

                    ctx.beginPath();
                    ctx.arc(x, y, dotRadius, 0, Math.PI * 2);
                    ctx.fillStyle = root.tickColor;
                    ctx.fill();
                }
            }

            // Pointed hands with a wide base at the center and a short tail.
            function drawHand(angle, length, tail, baseWidth, color) {
                const half = Math.max(1, baseWidth / 2);

                ctx.save();
                ctx.rotate(angle);

                ctx.beginPath();
                ctx.moveTo(-half, 0);
                ctx.lineTo(0, -length);
                ctx.lineTo(half, 0);
                ctx.lineTo(0, tail);
                ctx.closePath();
                ctx.fillStyle = color;
                ctx.fill();

                ctx.restore();
            }

            // The hour hand is deliberately short and broad; the minute hand
            // is much longer and slimmer so they read apart at a glance.
            drawHand(hours / 12 * Math.PI * 2, r * 0.42, r * 0.05, r * 0.20, root.hourHandColor);
            drawHand(minutes / 60 * Math.PI * 2, r * 0.80, r * 0.08, r * 0.12, root.minuteHandColor);

            // Second hand stays a thin pointer, like the original clock.
            ctx.save();
            ctx.rotate(seconds / 60 * Math.PI * 2);
            ctx.beginPath();
            ctx.moveTo(0, r * 0.18);
            ctx.lineTo(0, -r * 0.86);
            ctx.lineWidth = Math.max(1, r * 0.025);
            ctx.strokeStyle = root.secondHandColor;
            ctx.stroke();
            ctx.restore();

            ctx.beginPath();
            ctx.arc(0, 0, Math.max(2, r * 0.05), 0, Math.PI * 2);
            ctx.fillStyle = root.secondHandColor;
            ctx.fill();

            ctx.restore();
        }
    }

    Timer {
        interval: root.updateInterval
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: clockCanvas.requestPaint()
    }
}
