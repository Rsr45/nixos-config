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
    property color outerBorderColor: "#8a909a"
    property color innerBorderColor: "#3f4550"
    property real outerBorderWidth: Math.max(1, diameter * 0.045)
    property real innerBorderWidth: Math.max(1, diameter * 0.025)
    property real borderGap: Math.max(1, diameter * 0.015)
    property int updateInterval: 50

    readonly property real diameter: Math.min(width, height)
    readonly property real frameInset: outerBorderWidth + borderGap + innerBorderWidth
    readonly property real radius: diameter / 2 - frameInset - Math.max(1, diameter * 0.02)
    readonly property real lineMarkerWidth: Math.max(3, radius * 0.060)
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

            const side = Math.min(width, height);
            if (side <= 0)
                return;

            const outerWidth = root.outerBorderWidth;
            const innerWidth = root.innerBorderWidth;
            const gap = root.borderGap;
            const frameOffsetX = (width - side) / 2;
            const frameOffsetY = (height - side) / 2;

            function bevelFrame(x, y, size, thickness, color) {
                const ix = x + thickness;
                const iy = y + thickness;
                const ii = size - thickness * 2;
                const light = Qt.lighter(color, 1.55);
                const midLight = Qt.lighter(color, 1.18);
                const dark = Qt.darker(color, 1.35);
                const deepDark = Qt.darker(color, 1.95);

                ctx.beginPath();
                ctx.moveTo(x, y);
                ctx.lineTo(x + size, y);
                ctx.lineTo(ix + ii, iy);
                ctx.lineTo(ix, iy);
                ctx.closePath();
                ctx.fillStyle = light;
                ctx.fill();

                ctx.beginPath();
                ctx.moveTo(x, y);
                ctx.lineTo(ix, iy);
                ctx.lineTo(ix, iy + ii);
                ctx.lineTo(x, y + size);
                ctx.closePath();
                ctx.fillStyle = midLight;
                ctx.fill();

                ctx.beginPath();
                ctx.moveTo(x + size, y);
                ctx.lineTo(x + size, y + size);
                ctx.lineTo(ix + ii, iy + ii);
                ctx.lineTo(ix + ii, iy);
                ctx.closePath();
                ctx.fillStyle = dark;
                ctx.fill();

                ctx.beginPath();
                ctx.moveTo(x, y + size);
                ctx.lineTo(ix, iy + ii);
                ctx.lineTo(ix + ii, iy + ii);
                ctx.lineTo(x + size, y + size);
                ctx.closePath();
                ctx.fillStyle = deepDark;
                ctx.fill();
            }

            ctx.save();
            ctx.translate(frameOffsetX, frameOffsetY);

            const backgroundGradient = ctx.createLinearGradient(0, 0, 0, side);
            backgroundGradient.addColorStop(0, Qt.lighter(root.backgroundColor, 1.16));
            backgroundGradient.addColorStop(0.5, root.backgroundColor);
            backgroundGradient.addColorStop(1, Qt.darker(root.backgroundColor, 1.22));
            ctx.fillStyle = backgroundGradient;
            ctx.fillRect(0, 0, side, side);

            bevelFrame(0, 0, side, outerWidth, root.outerBorderColor);
            bevelFrame(outerWidth + gap, outerWidth + gap, side - (outerWidth + gap) * 2, innerWidth, root.innerBorderColor);

            ctx.restore();

            const r = root.radius;
            if (r <= 0)
                return;

            const now = new Date();
            const seconds = now.getSeconds() + now.getMilliseconds() / 1000;
            const minutes = now.getMinutes() + seconds / 60;
            const hours = (now.getHours() % 12) + minutes / 60;

            ctx.save();
            ctx.translate(width / 2, height / 2);

            ctx.beginPath();
            ctx.arc(0, 0, r, 0, Math.PI * 2);
            ctx.fillStyle = root.faceColor;
            ctx.fill();

            for (let i = 0; i < 12; i++) {
                const angle = i * Math.PI / 6;
                const outer = r - r * 0.03;

                if (i % 3 === 0) {
                    ctx.save();
                    ctx.rotate(angle);

                    const halfWidth = root.lineMarkerWidth / 2;
                    const inner = outer - r * 0.28;
                    const shadow = Qt.darker(root.tickColor, 2.4);
                    const highlight = Qt.lighter(root.tickColor, 1.55);

                    const gradient = ctx.createLinearGradient(-halfWidth, 0, halfWidth, 0);
                    gradient.addColorStop(0, shadow);
                    gradient.addColorStop(0.30, root.tickColor);
                    gradient.addColorStop(0.50, highlight);
                    gradient.addColorStop(0.70, root.tickColor);
                    gradient.addColorStop(1, shadow);

                    ctx.beginPath();
                    ctx.rect(-halfWidth, -outer, halfWidth * 2, outer - inner);
                    ctx.fillStyle = gradient;
                    ctx.fill();
                    ctx.lineWidth = Math.max(0.75, r * 0.008);
                    ctx.strokeStyle = shadow;
                    ctx.stroke();

                    ctx.restore();
                } else {
                    const dotDistance = outer - r * 0.12;
                    const dotRadius = Math.max(1.5, r * 0.035);
                    const x = Math.sin(angle) * dotDistance;
                    const y = -Math.cos(angle) * dotDistance;
                    const shadow = Qt.darker(root.dotMarkerColor, 2.4);
                    const highlight = Qt.lighter(root.dotMarkerColor, 1.65);

                    const gradient = ctx.createRadialGradient(x - dotRadius * 0.35, y - dotRadius * 0.35, dotRadius * 0.1, x, y, dotRadius);
                    gradient.addColorStop(0, highlight);
                    gradient.addColorStop(0.55, root.dotMarkerColor);
                    gradient.addColorStop(1, shadow);

                    // ctx.beginPath();
                    // ctx.arc(x, y, dotRadius, 0, Math.PI * 2);
                    // ctx.fillStyle = gradient;
                    // ctx.fill();
                    // ctx.lineWidth = Math.max(0.75, r * 0.006);
                    // ctx.strokeStyle = shadow;
                    // ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(x, y, dotRadius, 0, Math.PI * 2);
                    ctx.fillStyle = gradient;
                    ctx.fill();
                }
            }

            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            function drawHand(angle, length, tail, shaftWidth, color, roundTip) {
                const half = Math.max(0.75, shaftWidth / 2);
                const tipHalf = roundTip ? Math.max(0.55, half * 0.55) : Math.max(0.30, half * 0.10);
                const edge = Qt.darker(color, 2.8);
                const light = Qt.lighter(color, 1.75);
                const midLight = Qt.lighter(color, 1.2);

                ctx.save();
                ctx.rotate(angle);

                const gradient = ctx.createLinearGradient(-half, 0, half, 0);
                gradient.addColorStop(0, edge);
                gradient.addColorStop(0.22, Qt.darker(color, 1.25));
                gradient.addColorStop(0.46, light);
                gradient.addColorStop(0.58, midLight);
                gradient.addColorStop(0.80, color);
                gradient.addColorStop(1, edge);

                ctx.beginPath();
                ctx.moveTo(-half, tail);

                if (roundTip) {
                    ctx.lineTo(-tipHalf, -length + tipHalf);
                    ctx.arc(0, -length + tipHalf, tipHalf, Math.PI, Math.PI * 2);
                } else {
                    ctx.lineTo(-tipHalf, -length);
                    ctx.lineTo(tipHalf, -length);
                }

                ctx.lineTo(half, tail);
                ctx.closePath();

                ctx.fillStyle = gradient;
                ctx.fill();
                ctx.lineWidth = Math.max(0.75, r * 0.007);
                ctx.strokeStyle = edge;
                ctx.stroke();

                ctx.restore();
            }

            drawHand(hours / 12 * Math.PI * 2, root.hourLength, r * 0.08, root.lineMarkerWidth, root.hourHandColor, true);
            drawHand(minutes / 60 * Math.PI * 2, root.minuteLength, r * 0.10, root.lineMarkerWidth, root.minuteHandColor, true);
            drawHand(seconds / 60 * Math.PI * 2, root.secondLength, r * 0.18, Math.max(1, r * 0.018), root.secondHandColor, false);

            const centerOutline = Qt.darker(root.secondHandColor, 2.6);
            const centerLight = Qt.lighter(root.secondHandColor, 1.6);
            const centerGradient = ctx.createRadialGradient(-r * 0.02, -r * 0.02, r * 0.005, 0, 0, Math.max(1.5, r * 0.045));
            centerGradient.addColorStop(0, centerLight);
            centerGradient.addColorStop(0.6, root.secondHandColor);
            centerGradient.addColorStop(1, centerOutline);

            ctx.beginPath();
            ctx.arc(0, 0, Math.max(1.5, r * 0.045), 0, Math.PI * 2);
            ctx.fillStyle = centerGradient;
            ctx.fill();
            ctx.lineWidth = Math.max(0.75, r * 0.007);
            ctx.strokeStyle = centerOutline;
            ctx.stroke();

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
