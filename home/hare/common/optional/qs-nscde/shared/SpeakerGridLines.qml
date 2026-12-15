import QtQuick
import qs.shared

RecessedPanel {
    id: root

    implicitWidth: 36
    implicitHeight: 56
    color: "transparent"
    raised: true

    Canvas {
        anchors.fill: parent
        anchors.margins: 2

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const step = 2;

            for (let y = 0; y <= height; y += step) {
                ctx.fillStyle = Colors.panelShadow;
                ctx.fillRect(0, y, width, 1);

                ctx.fillStyle = Colors.panelLight;
                ctx.fillRect(0, y + 1, width, 0.5);
            }
        }
    }
}
