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
        color: face.idle ? "#000000" : "#341729"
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
                Rectangle {
                    x: 0
                    y: 0
                    width: 400
                    height: 400
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#ffcd96"
                        }
                        GradientStop {
                            position: 1
                            color: "#ff8851"
                        }
                    }
                }
                DialCircle {
                    cx: 200
                    cy: 196 + face.m * 0.72
                    r: 51
                    paint: "#fff1c8"
                    weight: 0
                }
                Shape {

                    ShapePath {
                        fillColor: "#e77043"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,0 L 180,0 L 84,66 L 34,132 L 88,231 L 59,252 L 159,307 L 0,343 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#cb4a2d"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -14,13 L 166,13 L 70,79 L 20,145 L 74,244 L 45,265 L 145,320 L -14,356 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#92352b"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -28,26 L 152,26 L 56,92 L 6,158 L 60,257 L 31,278 L 131,333 L -28,369 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#56202a"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -42,39 L 138,39 L 42,105 L -8,171 L 46,270 L 17,291 L 117,346 L -42,382 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#341729"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -56,52 L 124,52 L 28,118 L -22,184 L 32,283 L 3,304 L 103,359 L -56,395 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#e77043"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 400,0 L 220,0 L 316,66 L 366,132 L 312,231 L 341,252 L 241,307 L 400,343 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#cb4a2d"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 414,13 L 234,13 L 330,79 L 380,145 L 326,244 L 355,265 L 255,320 L 414,356 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#92352b"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 428,26 L 248,26 L 344,92 L 394,158 L 340,257 L 369,278 L 269,333 L 428,369 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#56202a"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 442,39 L 262,39 L 358,105 L 408,171 L 354,270 L 383,291 L 283,346 L 442,382 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#341729"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 456,52 L 276,52 L 372,118 L 422,184 L 368,283 L 397,304 L 297,359 L 456,395 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#7e302b"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,250 L 151,274 L 241,263 L 400,283 L 400,400 L 0,400 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#351929"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,260 L 184,297 L 300,269 L 400,252 L 400,400 L 0,400 Z"
                        }
                    }
                }
            }
            Shape {
                visible: !face.artworkEnabled
                opacity: 0.65
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#db925d"
                    strokeWidth: 2
                    PathSvg {
                        path: "M 180,0 L 84,66 L 34,132 L 88,231 L 59,252 L 159,307 M 220,0 L 316,66 L 366,132 L 312,231 L 341,252 L 241,307 M 0,250 L 151,274 L 241,263 L 400,283"
                    }
                }
            }
            DialCircle {
                cx: 200
                cy: 196 + face.m * 0.72
                r: 51
                paint: "#fff1c8"
                weight: 0
                visible: !face.artworkEnabled
                opacity: 0.85
            }
            Repeater {
                model: 3
                delegate: Item {

                    required property int index
                    Item {
                        x: 133 + 34 * index + 25 * face.phase
                        y: 270 - index * 2
                        DialCircle {
                            cx: 0
                            cy: -11
                            r: 6
                            paint: face.ink("#381927")
                            weight: 0
                        }
                        DialLine {
                            x1: -9
                            y1: -7
                            x2: 9
                            y2: -7
                            stroke: face.ink("#381927")
                            weight: 6
                        }
                        DialLine {
                            x1: 8
                            y1: -7
                            x2: 13
                            y2: -17
                            stroke: face.ink("#381927")
                            weight: 3
                        }
                        DialLine {
                            x1: -6
                            y1: -6
                            x2: -(6 + 3 * Math.sin(face.phase * 15))
                            y2: 1
                            stroke: face.ink("#381927")
                            weight: 2
                        }
                        DialLine {
                            x1: 6
                            y1: -6
                            x2: 6 + 3 * Math.sin(face.phase * 15)
                            y2: 1
                            stroke: face.ink("#381927")
                            weight: 2
                        }
                    }
                }
            }
            DialText {
                value: face.timeText
                cx: 200
                cy: 118
                px: 71
                paint: "#351729"
                limit: 233
            }
            DialText {
                value: face.dateText
                cx: 200
                cy: 321
                px: 22
                paint: "#ffe7c0"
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
                paint: "#ed8643"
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
