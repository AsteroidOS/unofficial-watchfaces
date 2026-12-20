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
        color: face.idle ? "#000000" : "#170938"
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
                circ(132 + 136 * m / 59, 248, 3, "#6ef4fb");
                return;
            }
            rect(0, 0, 400, 400, grad(0, 322, "#0e1039", "#d61583"));
            circ(200, 188, 80, grad(108, 255, "#ffcf6a", "#ff3762"));
            for (i = 0; i < 8; i++)
                rect(116, 155 + i * 11, 168, 2 + i * .45, "#a82370");
            poly([0, 170, 41, 194, 88, 177, 154, 225, 249, 225, 314, 178, 400, 204, 400, 400, 0, 400], "#101542");
            for (i = 0; i <= 12; i++)
                line(200, 222, i * 80 - 280, 400, "#334bcc", 1.3);
            for (i = 0; i < 9; i++) {
                y = 225 + 2.2 * i * i;
                line(0, y, 400, y, "#6b58cc", 1);
            }
            poly([28, 400, 177, 224, 222, 224, 372, 400], "#090c26");
            line(28, 400, 177, 224, "#ec4f97", 3);
            line(222, 224, 372, 400, "#28dae8", 3);
            poly([123, 295, 131, 271, 149, 264, 163, 241, 237, 241, 251, 264, 269, 271, 277, 295, 258, 311, 142, 311], "#462b69");
            poly([155, 263, 168, 245, 232, 245, 245, 263], "#201232");
            rect(131, 275, 138, 20, "#0b102b");
            for (i = 0; i < 2; i++) {
                c.shadowColor = "#ff305d";
                c.shadowBlur = 6 + q * 18;
                rect(137 + 82 * i, 280, 44, 8, "#ff2856");
                rect(137 + 82 * i, 282, 44, 2, "#ffdfaa");
            }
            c.shadowBlur = 0;
            txt(time, 200, 107, 75, "#101334", 248);
            txt(time, 200, 103, 75, "#8affff", 248);
            txt(date, 200, 333, 18, "#ffcddd");
        }
    }
}
