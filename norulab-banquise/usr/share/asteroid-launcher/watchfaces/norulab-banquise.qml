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
        color: face.idle ? "#000000" : "#073356"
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
                    height: 202
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#142c55"
                        }
                        GradientStop {
                            position: 1
                            color: "#ffd097"
                        }
                    }
                }
                DialCircle {
                    cx: 295
                    cy: 136
                    r: 36 + face.q * 2
                    paint: "#ffe8be"
                    weight: 0
                }
                Rectangle {
                    x: 0
                    y: 201
                    width: 400
                    height: 199
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#2892bc"
                        }
                        GradientStop {
                            position: 1
                            color: "#031b39"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#edfaff"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,202 L 93,163 L 112,175 L 219,75 L 247,126 L 262,109 L 365,202 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#58a6c4"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 128,202 L 219,75 L 206,151 L 261,116 L 227,202 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#116d9b"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,204 L 120,204 L 148,259 L 218,206 L 400,204 L 342,216 L 279,240 L 229,226 L 147,324 L 113,224 Z"
                        }
                    }
                }
            }
            Shape {
                visible: !face.artworkEnabled
                opacity: 0.75
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#d4f4ff"
                    strokeWidth: 2
                    PathSvg {
                        path: "M 0,202 L 93,163 L 112,175 L 219,75 L 247,126 L 262,109 L 365,202"
                    }
                }
            }
            DialCircle {
                visible: !face.artworkEnabled
                cx: 295
                cy: 136
                r: 36 + face.q * 2
                paint: "#ffe8be"
                weight: 2
            }
            DialLine {
                x1: 0
                y1: 203
                x2: 400
                y2: 203
                stroke: "#beefff"
                weight: 3
            }
            DialText {
                value: face.hoursText
                cx: 119
                cy: 122
                px: 87
                paint: "#ffffff"
                limit: 118
            }
            DialText {
                value: face.minutesText
                cx: 277
                cy: 278
                px: 86
                paint: "#ffffff"
                limit: 120
            }
            Item {
                x: 112
                y: 234 + face.m * 0.88 + face.q * 7
                rotation: (0.27 + face.q * 0.4) * 180 / Math.PI
                transformOrigin: Item.TopLeft
                Shape {

                    ShapePath {
                        fillColor: "#071027"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -46,-5 L -54,-18 L -39,-9 L -18,-9 L -14,-25 L -4,-10 L 15,-11 L 32,-4 L 40,4 L 36,9 L 10,12 L 0,23 L -4,12 L -35,1 L -53,7 Z"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#f0fcfe"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M -25,-2 L 7,5 L 36,6 L 25,11 L 0,10 Z"
                        }
                    }
                }
                DialCircle {
                    cx: 20
                    cy: -3
                    r: 3
                    paint: "#ffffff"
                    weight: 0
                }
            }
            Repeater {
                model: 3
                delegate: Item {

                    required property int index
                    DialCircle {
                        cx: 160 + index * 9
                        cy: 244 - index * 10 - face.phase * 12
                        r: 2 + index
                        paint: "#b4e6f4"
                        weight: 1
                    }
                }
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
                paint: "#aeddf7"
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
