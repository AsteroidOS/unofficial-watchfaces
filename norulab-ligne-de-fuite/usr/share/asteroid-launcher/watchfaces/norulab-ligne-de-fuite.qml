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
        color: face.idle ? "#000000" : "#170938"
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
                            color: "#0e1039"
                        }
                        GradientStop {
                            position: 1
                            color: "#d61583"
                        }
                    }
                }
                Rectangle {
                    x: 120
                    y: 108
                    width: 160
                    height: 160
                    radius: 80
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#ffcf6a"
                        }
                        GradientStop {
                            position: 1
                            color: "#ff3762"
                        }
                    }
                }
                Repeater {
                    model: 8
                    delegate: Item {

                        required property int index
                        Rectangle {
                            x: 116
                            y: 155 + index * 11
                            width: 168
                            height: 2 + index * 0.45
                            color: "#a82370"
                        }
                    }
                }
                Shape {

                    ShapePath {
                        fillColor: "#101542"
                        strokeColor: "transparent"
                        strokeWidth: 0
                        PathSvg {
                            path: "M 0,170 L 41,194 L 88,177 L 154,225 L 249,225 L 314,178 L 400,204 L 400,400 L 0,400 Z"
                        }
                    }
                }
            }
            Repeater {
                model: 13
                delegate: Item {

                    required property int index
                    DialLine {
                        x1: 200
                        y1: 222
                        x2: index * 80 - 280
                        y2: 400
                        stroke: face.ink("#334bcc")
                        weight: 1.3
                    }
                }
            }
            Repeater {
                model: 9
                delegate: Item {

                    required property int index
                    DialLine {
                        x1: 0
                        y1: 225 + 2.2 * index * index
                        x2: 400
                        y2: 225 + 2.2 * index * index
                        stroke: face.ink("#6b58cc")
                        weight: 1
                    }
                }
            }
            Shape {
                visible: face.artworkEnabled
                ShapePath {
                    fillColor: "#090c26"
                    strokeColor: "transparent"
                    strokeWidth: 0
                    PathSvg {
                        path: "M 28,400 L 177,224 L 222,224 L 372,400 Z"
                    }
                }
            }
            DialLine {
                x1: 28
                y1: 400
                x2: 177
                y2: 224
                stroke: "#ec4f97"
                weight: 3
            }
            DialLine {
                x1: 222
                y1: 224
                x2: 372
                y2: 400
                stroke: "#28dae8"
                weight: 3
            }
            Shape {

                ShapePath {
                    fillColor: "#462b69"
                    strokeColor: "transparent"
                    strokeWidth: 0
                    PathSvg {
                        path: "M 123,295 L 131,271 L 149,264 L 163,241 L 237,241 L 251,264 L 269,271 L 277,295 L 258,311 L 142,311 Z"
                    }
                }
            }
            Shape {

                ShapePath {
                    fillColor: "#201232"
                    strokeColor: "transparent"
                    strokeWidth: 0
                    PathSvg {
                        path: "M 155,263 L 168,245 L 232,245 L 245,263 Z"
                    }
                }
            }
            Rectangle {
                x: 131
                y: 275
                width: 138
                height: 20
                color: "#0b102b"
            }
            Repeater {
                model: 2
                delegate: Item {

                    required property int index
                    Rectangle {
                        x: 133 + 82 * index
                        y: 276 - face.q * 3
                        width: 52
                        height: 16 + face.q * 6
                        color: "#ff305d"
                        opacity: 0.22 + face.q * 0.22
                        radius: 6
                    }
                    Rectangle {
                        x: 137 + 82 * index
                        y: 280
                        width: 44
                        height: 8
                        color: "#ff2856"
                    }
                    Rectangle {
                        x: 137 + 82 * index
                        y: 282
                        width: 44
                        height: 2
                        color: "#ffdfaa"
                    }
                }
            }
            DialText {
                value: face.timeText
                cx: 200
                cy: 107
                px: 75
                paint: "#101334"
                limit: 248
                visible: face.artworkEnabled
            }
            DialText {
                value: face.timeText
                cx: 200
                cy: 103
                px: 75
                paint: "#8affff"
                limit: 248
            }
            DialText {
                value: face.dateText
                cx: 200
                cy: 333
                px: 18
                paint: "#ffcddd"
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
                paint: "#6ef4fb"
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
