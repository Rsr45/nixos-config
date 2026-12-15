import QtQuick

Item {
    id: root

    implicitWidth: 40
    implicitHeight: implicitWidth

    property color faceColor: "transparent"
    property color borderColor: "#242424"
    property color tickColor: "#214313"
    property color hourHandColor: "#ff5555"
    property color minuteHandColor: "#ff5555"
    property color secondHandColor: "#ff5555"
    property int updateInterval: 50

    readonly property real diameter: Math.min(width, height)
    readonly property real radius: diameter / 2 - Math.max(1, diameter * 0.02)
    readonly property real hourLength: radius * 0.50
    readonly property real minuteLength: radius * 0.72
    readonly property real secondLength: radius * 0.86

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

            // ctx.beginPath();
            // ctx.arc(0, 0, r, 0, Math.PI * 2);
            // ctx.fillStyle = root.faceColor;
            // ctx.fill();
            // ctx.lineWidth = Math.max(1, r * 0.035);
            // ctx.strokeStyle = root.borderColor;
            // ctx.stroke();

            ctx.beginPath();
            ctx.arc(0, 0, r, 0, Math.PI * 2);
            ctx.fillStyle = root.faceColor;
            ctx.fill();

            // for (let i = 0; i < 60; i++) {
            //     const angle = i * Math.PI / 30;
            //     const major = i % 5 === 0;
            //     const outer = r - r * 0.02;
            //     const inner = outer - (major ? r * 0.16 : r * 0.07);
            //
            //     ctx.beginPath();
            //     ctx.moveTo(Math.sin(angle) * inner, -Math.cos(angle) * inner);
            //     ctx.lineTo(Math.sin(angle) * outer, -Math.cos(angle) * outer);
            //     ctx.lineWidth = major ? Math.max(1.5, r * 0.030) : Math.max(1, r * 0.010);
            //     ctx.strokeStyle = root.tickColor;
            //     ctx.stroke();
            // }

            for (let i = 0; i < 12; i++) {
                const angle = i * Math.PI / 6;
                const outer = r - r * 0.03;

                if (i % 3 === 0) {
                    const inner = outer - r * 0.24;

                    ctx.beginPath();
                    ctx.moveTo(Math.sin(angle) * inner, -Math.cos(angle) * inner);
                    ctx.lineTo(Math.sin(angle) * outer, -Math.cos(angle) * outer);
                    ctx.lineWidth = Math.max(2, r * 0.060);
                    ctx.lineCap = "butt";
                    ctx.strokeStyle = root.tickColor;
                    ctx.stroke();
                } else {
                    const dotDistance = outer - r * 0.12;
                    const dotRadius = Math.max(1.5, r * 0.035);

                    ctx.beginPath();
                    ctx.arc(Math.sin(angle) * dotDistance, -Math.cos(angle) * dotDistance, dotRadius, 0, Math.PI * 2);
                    ctx.fillStyle = root.tickColor;
                    ctx.fill();
                }
            }

            ctx.lineCap = "round";

            function drawHand(angle, length, tail, lineWidth, color) {
                ctx.save();
                ctx.rotate(angle);
                ctx.beginPath();
                ctx.moveTo(0, tail);
                ctx.lineTo(0, -length);
                ctx.lineWidth = lineWidth;
                ctx.strokeStyle = color;
                ctx.stroke();
                ctx.restore();
            }

            drawHand(hours / 12 * Math.PI * 2, root.hourLength, r * 0.08, Math.max(2, r * 0.075), root.hourHandColor);
            drawHand(minutes / 60 * Math.PI * 2, root.minuteLength, r * 0.10, Math.max(1.5, r * 0.045), root.minuteHandColor);
            drawHand(seconds / 60 * Math.PI * 2, root.secondLength, r * 0.18, Math.max(1, r * 0.018), root.secondHandColor);

            ctx.beginPath();
            ctx.arc(0, 0, Math.max(1.5, r * 0.045), 0, Math.PI * 2);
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
