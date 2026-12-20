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
        color: face.idle ? "#000000" : "#073356"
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
                circ(132 + 136 * m / 59, 248, 3, "#aeddf7");
                return;
            }
            rect(0, 0, 400, 202, grad(0, 202, "#142c55", "#ffd097"));
            circ(295, 136, 36 + q * 2, "#ffe8be");
            rect(0, 201, 400, 199, grad(201, 400, "#2892bc", "#031b39"));
            poly([0, 202, 93, 163, 112, 175, 219, 75, 247, 126, 262, 109, 365, 202], "#edfaff");
            poly([128, 202, 219, 75, 206, 151, 261, 116, 227, 202], "#58a6c4");
            poly([0, 204, 120, 204, 148, 259, 218, 206, 400, 204, 342, 216, 279, 240, 229, 226, 147, 324, 113, 224], "#116d9b");
            line(0, 203, 400, 203, "#beefff", 3);
            txt(H, 119, 122, 87, "#ffffff", 118);
            txt(M, 277, 278, 86, "#ffffff", 120);
            c.save();
            c.translate(112, 234 + m * .88 + q * 7);
            c.rotate(.27 + q * .4);
            poly([-46, -5, -54, -18, -39, -9, -18, -9, -14, -25, -4, -10, 15, -11, 32, -4, 40, 4, 36, 9, 10, 12, 0, 23, -4, 12, -35, 1, -53, 7], "#071027");
            poly([-25, -2, 7, 5, 36, 6, 25, 11, 0, 10], "#f0fcfe");
            circ(20, -3, 3, "#ffffff");
            c.restore();
            for (i = 0; i < 3; i++)
                circ(160 + i * 9, 244 - i * 10 - p * 12, 2 + i, "#b4e6f4", 1);
        }
    }
}
