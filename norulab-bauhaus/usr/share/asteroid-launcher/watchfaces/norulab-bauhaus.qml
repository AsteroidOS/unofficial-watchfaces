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
        color: face.idle ? "#000000" : "#fff1c9"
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
            function ticks(k) {
                for (var n = 0; n < 60; n++) {
                    var b = n * pi / 30, l = n % 5 ? 180 : 169;
                    line(200 + 188 * Math.sin(b), 200 - 188 * Math.cos(b), 200 + l * Math.sin(b), 200 - l * Math.cos(b), k, n % 5 ? 1 : 4);
                }
            }
            if (a) {
                c.translate((m % 3 - 1) * 4, (Math.floor(m / 3) % 3 - 1) * 4);
                txt(time, 200, 195, 65, "#d3d8e0", 260);
                line(132, 248, 268, 248, "#303439", 2);
                circ(132 + 136 * m / 59, 248, 3, "#ff6242");
                return;
            }
            poly([0, 400, 400, 0, 400, 400], "#ff512d");
            circ(109, 120, 50, "#ffb82b");
            txt(H, 169, 196, 171, "#191919", 182);
            ticks("#302721");
            t = (m - 7 * (1 - p)) * pi / 30;
            line(200, 200, 200 + 139 * Math.sin(t), 200 - 139 * Math.cos(t), "#151719", 6);
            x = 200 + 139 * Math.sin(t);
            y = 200 - 139 * Math.cos(t);
            circ(x, y, 25, "#151719");
            txt(M, x, y, 23, "#fff7dd");
            circ(200, 200, 7, "#fff6d8");
            txt(date, 200, 315, 17, "#232427");
        }
    }
}
