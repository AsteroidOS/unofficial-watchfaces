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
        color: face.idle ? "#000000" : "#fff5db"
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
            function hand(angle, len, w, k) {
                var b = angle * pi / 180;
                line(200 - 13 * Math.sin(b), 200 + 13 * Math.cos(b), 200 + len * Math.sin(b), 200 - len * Math.cos(b), k, w);
            }
            function ticks(k) {
                for (var n = 0; n < 60; n++) {
                    var b = n * pi / 30, l = n % 5 ? 180 : 169;
                    line(200 + 188 * Math.sin(b), 200 - 188 * Math.cos(b), 200 + l * Math.sin(b), 200 - l * Math.cos(b), k, n % 5 ? 1 : 4);
                }
            }
            if (a) {
                c.translate((m % 3 - 1) * 4, (Math.floor(m / 3) % 3 - 1) * 4);
                hand(h * 30 + m * .5, 105, 6, "#d6dbe2");
                hand(m * 6, 138, 4, "#efc78d");
                circ(200, 200, 6, "#d6dbe2");
                for (i = 0; i < 4; i++)
                    circ(200 + 158 * Math.sin(i * pi / 2), 200 - 158 * Math.cos(i * pi / 2), 3, "#a6a6a6");
                return;
            }
            for (i = -32; i < 32; i++) {
                t = i * pi / 60;
                line(200, 364, 200 + 520 * Math.sin(t), 364 - 520 * Math.cos(t), Math.abs(i - 54 * p + 27) < 3 ? "#c8a572" : i % 2 ? "#efdab6" : "#faebcb", 6);
            }
            circ(200, 200, 189, "#98733f", 3);
            ticks("#514131");
            for (i = 0; i < 4; i++)
                txt(String(i ? i * 3 : 12), 200 + 143 * Math.sin(i * pi / 2), 200 - 143 * Math.cos(i * pi / 2), 26, "#263543");
            txt(date, 200, 281, 18, "#263543");
            hand(h * 30 + m * .5, 102, 13, "#192f3c");
            hand(m * 6, 151, 7, "#bd3326");
            circ(200, 200, 10, "#c28a4b");
        }
    }
}
