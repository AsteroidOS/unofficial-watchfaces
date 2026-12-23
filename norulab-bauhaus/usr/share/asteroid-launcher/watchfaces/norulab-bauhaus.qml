// Copyright (c) 2026 Norulab
// SPDX-License-Identifier: MIT
import QtQuick
import QtQuick.Shapes

Item {
    id: face
    anchors.fill: parent
    clip: true
    readonly property bool idle: displayAmbient
    readonly property date instant: wallClock.time
    readonly property bool ampm: use12H.value
    readonly property int m: instant.getMinutes()
    readonly property int hr: instant.getHours()
    readonly property int h: ampm ? (hr % 12 || 12) : hr
    readonly property string hoursText: two(h)
    readonly property string minutesText: two(m)
    readonly property string timeText: hoursText + ":" + minutesText
    readonly property string dateText: two(instant.getDate()) + " / " + two(instant.getMonth() + 1)
    property real phase: 1
    readonly property real q: Math.sin(Math.PI * phase)
    // The launcher owns the wallpaper. Long press opts in to the original studio artwork.
    property bool artworkEnabled: false
    function two(x) {
        return ("0" + x).slice(-2);
    }
    function ink(value) {
        if (artworkEnabled || idle)
            return value;
        let col = Qt.color(value);
        let luminance = 0.2126 * col.r + 0.7152 * col.g + 0.0722 * col.b;
        return luminance < 0.58 ? Qt.rgba(col.r * 0.35 + 0.65, col.g * 0.35 + 0.65, col.b * 0.35 + 0.65, col.a) : col;
    }
    onIdleChanged: {
        wake.stop();
        phase = 1;
        if (!idle && visible)
            wake.restart();
    }
    onVisibleChanged: {
        if (!visible) {
            wake.stop();
            phase = 1;
        }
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
    component DialLine: Item {
        property real x1: 0
        property real y1: 0
        property real x2: 0
        property real y2: 0
        property color stroke: "white"
        property real weight: 1
        x: x1
        y: y1
        rotation: Math.atan2(y2 - y1, x2 - x1) * 180 / Math.PI
        transformOrigin: Item.TopLeft
        Rectangle {
            visible: !face.artworkEnabled && !face.idle && parent.weight >= 4
            x: -1
            y: -(parent.weight + 2.4) / 2
            width: Math.hypot(parent.x2 - parent.x1, parent.y2 - parent.y1) + 2
            height: parent.weight + 2.4
            color: "#aa15202a"
            antialiasing: true
        }
        Rectangle {
            y: -parent.weight / 2
            width: Math.hypot(parent.x2 - parent.x1, parent.y2 - parent.y1)
            height: parent.weight
            color: parent.stroke
            antialiasing: true
        }
    }
    component DialCircle: Rectangle {
        property real cx: 0
        property real cy: 0
        property real r: 0
        property color paint: "white"
        property real weight: 0
        x: cx - r
        y: cy - r
        width: 2 * r
        height: width
        radius: r
        color: weight > 0 ? "transparent" : paint
        border.width: weight > 0 ? weight : (!face.artworkEnabled && !face.idle ? 1.2 : 0)
        border.color: weight > 0 ? paint : "#aa16202b"
        antialiasing: true
    }
    component DialText: Item {
        id: label
        property string value: ""
        property real cx: 0
        property real cy: 0
        property real px: 20
        property color paint: "white"
        property real limit: 345
        property bool contrast: !face.artworkEnabled && !face.idle
        x: cx
        y: cy
        // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
        Rectangle {
            visible: label.contrast
            width: Math.min(label.limit, glyph.width) + Math.max(4, label.px * 0.12)
            height: label.px * 0.90
            x: -width / 2
            y: -label.px * 0.65
            radius: Math.max(3, label.px * 0.07)
            color: "#a4131c25"
        }
        Text {
            id: glyph
            x: -width / 2
            y: -height / 2 - label.px * 0.21
            text: label.value
            color: label.contrast ? face.ink(label.paint) : label.paint
            font.pixelSize: label.px
            font.bold: true
            style: label.contrast ? Text.Outline : Text.Normal
            styleColor: "#161616"
            transform: Scale {
                origin.x: glyph.width / 2
                xScale: Math.min(1, label.limit / Math.max(1, glyph.width))
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: face.artworkEnabled
        color: face.idle ? "#000000" : "#fff1c9"
    }
    Item {
        anchors.centerIn: parent
        width: 400
        height: 400
        scale: Math.min(face.width, face.height) / 400
        Item {
            visible: !face.idle
            Item {
                visible: face.artworkEnabled
                Shape {

                    ShapePath {
                        fillColor: "#ff512d"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,400 L 400,0 L 400,400 Z"
                        }
                    }
                }
            }
            DialCircle {
                cx: 109
                cy: 120
                r: 50
                paint: "#ffb82b"
                weight: 0
            }
            DialText {
                value: face.hoursText
                cx: 169
                cy: 196
                px: 171
                paint: "#191919"
                limit: 182
            }
            Repeater {
                model: 60
                delegate: Item {

                    required property int index
                    DialLine {
                        x1: 200 + 188 * Math.sin(index * Math.PI / 30)
                        y1: 200 - 188 * Math.cos(index * Math.PI / 30)
                        x2: 200 + (index % 5 ? 180 : 169) * Math.sin(index * Math.PI / 30)
                        y2: 200 - (index % 5 ? 180 : 169) * Math.cos(index * Math.PI / 30)
                        stroke: face.ink("#302721")
                        weight: index % 5 ? 1 : 4
                    }
                }
            }
            DialLine {
                x1: 200
                y1: 200
                x2: 200 + 139 * Math.sin((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                y2: 200 - 139 * Math.cos((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                stroke: face.ink("#151719")
                weight: 6
            }
            DialCircle {
                cx: 200 + 139 * Math.sin((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                cy: 200 - 139 * Math.cos((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                r: 25
                paint: "#151719"
                weight: 0
            }
            DialText {
                value: face.minutesText
                cx: 200 + 139 * Math.sin((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                cy: 200 - 139 * Math.cos((face.m - 7 * (1 - face.phase)) * Math.PI / 30)
                px: 23
                paint: "#fff7dd"
                limit: 345
            }
            DialCircle {
                cx: 200
                cy: 200
                r: 7
                paint: "#fff6d8"
                weight: 0
            }
            DialText {
                value: face.dateText
                cx: 200
                cy: 315
                px: 17
                paint: "#232427"
                limit: 345
            }
        }
        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4
            DialText {
                value: face.timeText
                cx: 200
                cy: 195
                px: 65
                paint: "#d3d8e0"
                limit: 260
            }
            DialLine {
                x1: 132
                y1: 248
                x2: 268
                y2: 248
                stroke: "#303439"
                weight: 2
            }
            DialCircle {
                cx: 132 + 136 * face.m / 59
                cy: 248
                r: 3
                paint: "#ff6242"
                weight: 0
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: !face.idle
        preventStealing: false
        propagateComposedEvents: true
        onClicked: mouse => {
            mouse.accepted = false;
        }
        onDoubleClicked: mouse => {
            mouse.accepted = false;
        }
        onPressAndHold: face.artworkEnabled = !face.artworkEnabled
    }
}
