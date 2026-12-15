import QtQuick
import qs.shared

RecessedPanel {
    id: root

    implicitWidth: 36
    implicitHeight: 56
    color: "transparent"

    Canvas {
        anchors.fill: parent
        anchors.margins: 6

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const cols = 5;
            const rows = 10;
            const xStep = width / (cols - 1);
            const yStep = height / (rows - 1);

            function x(col) {
                return col * xStep;
            }

            function y(row) {
                return row * yStep;
            }

            const segments = [];
            for (let row = 0; row < rows; row++) {
                if (row % 2 === 0) {
                    for (let col = 0; col < cols - 1; col++)
                        segments.push([col, row, col + 1, row]);
                    if (row < rows - 1)
                        segments.push([cols - 1, row, cols - 1, row + 1]);
                } else {
                    for (let col = cols - 1; col > 0; col--)
                        segments.push([col, row, col - 1, row]);
                    if (row < rows - 1)
                        segments.push([0, row, 0, row + 1]);
                }
            }

            segments.push([1, 0, 1, 1]);
            segments.push([2, 2, 2, 3]);
            segments.push([1, 4, 1, 5]);
            segments.push([2, 5, 3, 5]);
            segments.push([0, 6, 1, 6]);

            function traceSegments() {
                ctx.beginPath();
                for (let i = 0; i < segments.length; i++) {
                    const segment = segments[i];
                    ctx.moveTo(x(segment[0]), y(segment[1]));
                    ctx.lineTo(x(segment[2]), y(segment[3]));
                }
            }

            ctx.save();
            ctx.translate(0.3, 0.35);
            ctx.lineWidth = 0.6;
            ctx.lineCap = "round";
            ctx.strokeStyle = Colors.panelLight;
            traceSegments();
            ctx.stroke();
            ctx.restore();

            ctx.lineWidth = 1;
            ctx.lineCap = "round";
            ctx.strokeStyle = Colors.panelShadow;
            traceSegments();
            ctx.stroke();

            for (let row = 0; row < rows; row++) {
                for (let col = 0; col < cols; col++) {
                    const cx = x(col);
                    const cy = y(row);

                    ctx.beginPath();
                    ctx.arc(cx, cy, 0.7, 0, Math.PI * 2);
                    ctx.fillStyle = Colors.panelShadow;
                    ctx.fill();

                    ctx.beginPath();
                    ctx.arc(cx + 0.15, cy + 0.2, 0.7, 0, Math.PI * 2);
                    ctx.lineWidth = 0.3;
                    ctx.strokeStyle = Colors.panelLight;
                    ctx.stroke();
                }
            }
        }
    }
}
