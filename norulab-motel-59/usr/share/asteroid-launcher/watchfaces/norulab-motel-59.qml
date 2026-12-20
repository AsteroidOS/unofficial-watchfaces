// Copyright (c) 2026 Norulab
// SPDX-License-Identifier: MIT
import QtQuick 2.15

Item {
    id: face
    anchors.fill: parent
    readonly property bool idle: displayAmbient
    readonly property date instant: wallClock.time
    readonly property bool ampm: use12H.value
    property real phase: 1
    onIdleChanged: {
        wake.stop();
        phase = 1;
        if (!idle && visible)
            wake.restart();
        dial.requestPaint();
    }
    onPhaseChanged: dial.requestPaint()
    onInstantChanged: dial.requestPaint()
    onAmpmChanged: dial.requestPaint()
    onVisibleChanged: {
        if (!visible) {
            wake.stop();
            phase = 1;
        } else
            dial.requestPaint();
    }
    NumberAnimation {
        id: wake
        target: face
        property: "phase"
        from: 0
        to: 1
        duration: 1100
        easing.type: Easing.OutQuad
    }
    Rectangle {
        anchors.fill: parent
        color: face.idle ? "#000000" : "#190c2d"
    }
    Canvas {
        id: dial
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.clearRect(0, 0, width, height);
            c.scale(width / 400, height / 400);
            var d = face.instant, m = d.getMinutes(), hr = d.getHours(), h = face.ampm ? (hr % 12 || 12) : hr;
            function two(x) {
                return ("0" + x).slice(-2);
            }
            var H = two(h), M = two(m), time = H + ":" + M, date = two(d.getDate()) + " / " + two(d.getMonth() + 1);
            var p = face.phase, q = Math.sin(Math.PI * p), pi = Math.PI, a = face.idle, i, j, x, y, r, t;
            function rect(x, y, w, h, k) {
                c.fillStyle = k;
                c.fillRect(x, y, w, h);
            }
            function line(x, y, u, v, k, w) {
                c.strokeStyle = k;
                c.lineWidth = w;
                c.beginPath();
                c.moveTo(x, y);
                c.lineTo(u, v);
                c.stroke();
            }
            function circ(x, y, r, k, w) {
                c.beginPath();
                c.arc(x, y, r, 0, 2 * pi, false);
                if (w) {
                    c.strokeStyle = k;
                    c.lineWidth = w;
                    c.stroke();
                } else {
                    c.fillStyle = k;
                    c.fill();
                }
            }
            function txt(s, x, y, size, k, max) {
                c.font = "bold " + size + "px sans-serif";
                c.textAlign = "center";
                c.textBaseline = "middle";
                c.fillStyle = k;
                c.save();
                c.translate(x, y);
                c.scale(Math.min(1, (max || 345) / Math.max(1, c.measureText(s).width)), 1);
                c.fillText(s, 0, 0);
                c.restore();
            }
            function grad(y, z, top, bottom) {
                var g = c.createLinearGradient(0, y, 0, z);
                g.addColorStop(0, top);
                g.addColorStop(1, bottom);
                return g;
            }
            if (a) {
                c.translate((m % 3 - 1) * 4, (Math.floor(m / 3) % 3 - 1) * 4);
                txt(time, 200, 195, 65, "#d3d8e0", 260);
                line(132, 248, 268, 248, "#303439", 2);
                circ(132 + 136 * m / 59, 248, 3, "#ff65ae");
                return;
            }
            rect(0, 0, 400, 400, grad(0, 400, "#190c2d", "#440d39"));
            c.save();
            c.translate(200, 200);
            c.rotate(-.29);
            for (i = -1; i < 2; i += 2) {
                line(-157, 65 * i, 157, 65 * i, i < 0 ? "#ff307d" : "#13f4da", 4);
                x = i * 80;
                y = i * 119;
                for (j = 0; j < 4; j++) {
                    t = j * pi / 4;
                    r = (j % 2 ? 13 : 24) * (1 + q * .5);
                    line(x + r * Math.sin(t), y + r * Math.cos(t), x - r * Math.sin(t), y - r * Math.cos(t), "#fff0c1", 3);
                }
            }
            c.globalAlpha = .58 + .42 * Math.abs(Math.cos(p * 13));
            c.shadowBlur = 15;
            c.shadowColor = "#ff1378";
            txt(H, -78, 0, 106, "#ff659a", 139);
            txt(":", 0, 0, 70, "#fff3d4");
            c.shadowColor = "#00e8ff";
            txt(M, 78, 0, 106, "#56f9ec", 139);
            c.restore();
            txt(date, 200, 339, 20, "#ffdfce");
        }
    }
}
