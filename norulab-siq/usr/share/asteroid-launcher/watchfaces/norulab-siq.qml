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
        color: face.idle ? "#000000" : "#341729"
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
            function poly(xy, k) {
                c.beginPath();
                c.moveTo(xy[0], xy[1]);
                for (var n = 2; n < xy.length; n += 2)
                    c.lineTo(xy[n], xy[n + 1]);
                c.closePath();
                c.fillStyle = k;
                c.fill();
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
                circ(132 + 136 * m / 59, 248, 3, "#ed8643");
                return;
            }
            rect(0, 0, 400, 400, grad(0, 334, "#ffcd96", "#ff8851"));
            circ(200, 196 + m * .72, 51, "#fff1c8");
            for (i = 0; i < 2; i++) {
                c.save();
                if (i) {
                    c.translate(400, 0);
                    c.scale(-1, 1);
                }
                for (j = 0; j < 5; j++) {
                    c.save();
                    c.translate(-14 * j, 13 * j);
                    poly([0, 0, 180, 0, 84, 66, 34, 132, 88, 231, 59, 252, 159, 307, 0, 343], ["#e77043", "#cb4a2d", "#92352b", "#56202a", "#341729"][j]);
                    c.restore();
                }
                c.restore();
            }
            poly([0, 250, 151, 274, 241, 263, 400, 283, 400, 400, 0, 400], "#7e302b");
            poly([0, 260, 184, 297, 300, 269, 400, 252, 400, 400, 0, 400], "#351929");
            for (i = 0; i < 3; i++) {
                x = 133 + 34 * i + 25 * p;
                y = 270 - i * 2;
                circ(x, y - 11, 6, "#381927");
                line(x - 9, y - 7, x + 9, y - 7, "#381927", 6);
                line(x + 8, y - 7, x + 13, y - 17, "#381927", 3);
                for (j = -1; j < 2; j += 2)
                    line(x + j * 6, y - 6, x + j * (6 + 3 * Math.sin(p * 15)), y + 1, "#381927", 2);
            }
            txt(time, 200, 118, 71, "#351729", 233);
            txt(date, 200, 321, 22, "#ffe7c0");
        }
    }
}
