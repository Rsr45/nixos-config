import QtQuick
import qs.shared

Canvas {
    id: root

    property color innerBorderColor: Colors.innerBorderColor
    property real thickness: Math.max(2, Math.min(width, height) * 0.035)
    property bool raised: false

    onInnerBorderColorChanged: requestPaint()
    onThicknessChanged: requestPaint()
    onRaisedChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);

        const t = Math.min(thickness, Math.min(width, height) / 2);
        if (t <= 0)
            return;

        const light = Qt.lighter(innerBorderColor, 1.55);
        const midLight = Qt.lighter(innerBorderColor, 1.18);
        const dark = Qt.darker(innerBorderColor, 1.35);
        const deepDark = Qt.darker(innerBorderColor, 1.95);

        const topColor = raised ? light : deepDark;
        const leftColor = raised ? midLight : dark;
        const rightColor = raised ? dark : midLight;
        const bottomColor = raised ? deepDark : light;

        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(width, 0);
        ctx.lineTo(width - t, t);
        ctx.lineTo(t, t);
        ctx.closePath();
        ctx.fillStyle = topColor;
        ctx.fill();

        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.lineTo(t, t);
        ctx.lineTo(t, height - t);
        ctx.lineTo(0, height);
        ctx.closePath();
        ctx.fillStyle = leftColor;
        ctx.fill();

        ctx.beginPath();
        ctx.moveTo(width, 0);
        ctx.lineTo(width, height);
        ctx.lineTo(width - t, height - t);
        ctx.lineTo(width - t, t);
        ctx.closePath();
        ctx.fillStyle = rightColor;
        ctx.fill();

        ctx.beginPath();
        ctx.moveTo(0, height);
        ctx.lineTo(t, height - t);
        ctx.lineTo(width - t, height - t);
        ctx.lineTo(width, height);
        ctx.closePath();
        ctx.fillStyle = bottomColor;
        ctx.fill();
    }
}
