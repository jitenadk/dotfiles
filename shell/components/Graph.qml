import QtQuick
import qs.config

// A small filled line graph of values from 0 to 1, newest on the right
Canvas {
    id: root
    property var values: []
    property color tint: Theme.accent
    property int slots: 40
    implicitWidth: 160
    implicitHeight: 40
    onValuesChanged: requestPaint()
    onTintChanged: requestPaint()
    onPaint: {
        const g = getContext("2d");
        g.reset();
        const n = values.length;
        if (n < 2) return;
        const step = width / (slots - 1), x0 = width - (n - 1) * step;
        const yAt = v => height - 2 - Math.max(0, Math.min(1, v)) * (height - 4);
        g.beginPath();
        g.moveTo(x0, yAt(values[0]));
        for (let i = 1; i < n; i++) g.lineTo(x0 + i * step, yAt(values[i]));
        g.lineWidth = 2;
        g.lineJoin = "round";
        g.strokeStyle = tint;
        g.stroke();
        g.lineTo(width, height);
        g.lineTo(x0, height);
        g.closePath();
        const fill = g.createLinearGradient(0, 0, 0, height);
        fill.addColorStop(0, Qt.alpha(tint, 0.35));
        fill.addColorStop(1, Qt.alpha(tint, 0));
        g.fillStyle = fill;
        g.fill();
    }
}
