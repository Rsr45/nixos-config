import QtQuick
import QtQuick.Layouts
import qs.shared

Rectangle {
    id: root

    Layout.alignment: Qt.AlignHCenter
    implicitWidth: 38
    implicitHeight: 78
    width: 38
    height: 78
    radius: 0
    // color: Colors.bgDarker
    color: "#7a1fa2"
    border.width: 1
    // border.color: Colors.border
    border.color: "#00e5ff"

    Canvas {
        id: clockCanvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const cx = width / 2;
            const cy = height / 2;
            const rx = Math.max(1, width / 2 - 4);
            const ry = Math.max(1, height / 2 - 4);

            for (let i = 0; i < 12; i++) {
                const angle = i * Math.PI / 6;
                const sin = Math.sin(angle);
                const cos = Math.cos(angle);

                if (i % 3 === 0) {
                    ctx.beginPath();
                    ctx.moveTo(cx + sin * rx, cy - cos * ry);
                    ctx.lineTo(cx + sin * rx * 0.78, cy - cos * ry * 0.78);
                    ctx.lineWidth = 2;
                    // ctx.strokeStyle = Colors.fg;
                    ctx.strokeStyle = "#ffea00";
                    ctx.stroke();
                } else {
                    ctx.beginPath();
                    ctx.arc(cx + sin * rx * 0.9, cy - cos * ry * 0.9, 1.2, 0, Math.PI * 2);
                    // ctx.fillStyle = Colors.fg;
                    ctx.fillStyle = "#ffea00";
                    ctx.fill();
                }
            }

            const now = new Date();
            const seconds = now.getSeconds() + now.getMilliseconds() / 1000;
            const minutes = now.getMinutes() + seconds / 60;
            const hours = (now.getHours() % 12) + minutes / 60;

            function drawHand(angle, length, lineWidth, color) {
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx + Math.sin(angle) * rx * length, cy - Math.cos(angle) * ry * length);
                ctx.lineWidth = lineWidth;
                ctx.lineCap = "round";
                ctx.strokeStyle = color;
                ctx.stroke();
            }

            // drawHand(hours / 12 * Math.PI * 2, 0.55, 2, Colors.fg);
            // drawHand(minutes / 60 * Math.PI * 2, 0.78, 1.5, Colors.fg);
            // drawHand(seconds / 60 * Math.PI * 2, 0.9, 1, Colors.accent);
            drawHand(hours / 12 * Math.PI * 2, 0.55, 2, "#ffea00");
            drawHand(minutes / 60 * Math.PI * 2, 0.78, 1.5, "#ffea00");
            drawHand(seconds / 60 * Math.PI * 2, 0.9, 1, "#ff3d00");

            ctx.beginPath();
            ctx.arc(cx, cy, 2, 0, Math.PI * 2);
            // ctx.fillStyle = Colors.accent;
            ctx.fillStyle = "#ff3d00";
            ctx.fill();
        }
    }

    Timer {
        interval: 50
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: clockCanvas.requestPaint()
    }
}
