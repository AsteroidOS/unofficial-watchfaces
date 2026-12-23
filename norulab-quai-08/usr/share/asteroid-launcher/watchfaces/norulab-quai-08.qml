// Copyright (c) 2026 Norulab
// SPDX-License-Identifier: MIT
import QtQuick
import QtQuick.Shapes

Item {
    id: face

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

    anchors.fill: parent
    clip: true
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

    Rectangle {
        anchors.fill: parent
        visible: face.artworkEnabled
        color: face.idle ? "#000000" : "#141b20"
    }

    Item {
        anchors.centerIn: parent
        width: 400
        height: 400
        scale: Math.min(face.width, face.height) / 400

        Item {
            visible: !face.idle

            Repeater {
                model: 2

                delegate: Item {
                    required property int index

                    Rectangle {
                        x: 40 + 165 * index
                        y: 103
                        width: 155
                        height: 190

                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: "#fff9e7"
                            }

                            GradientStop {
                                position: 1
                                color: "#c7c5b7"
                            }

                        }

                    }

                    Item {
                        x: 117 + 165 * index
                        y: 200

                        Item {
                            id: dialLabel1

                            property string value: index ? face.minutesText : face.hoursText
                            property real cx: 0
                            property real cy: 0
                            property real px: 121
                            property color paint: "#15232b"
                            property real limit: 146
                            property bool contrast: false

                            x: cx
                            y: cy

                            // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                            Rectangle {
                                visible: dialLabel1.contrast
                                width: Math.min(dialLabel1.limit, dialGlyph1.width) + Math.max(4, dialLabel1.px * 0.12)
                                height: dialLabel1.px * 0.9
                                x: -width / 2
                                y: -dialLabel1.px * 0.65
                                radius: Math.max(3, dialLabel1.px * 0.07)
                                color: "#a4131c25"
                            }

                            Text {
                                id: dialGlyph1

                                x: -width / 2
                                y: -height / 2 - dialLabel1.px * 0.21
                                text: dialLabel1.value
                                color: dialLabel1.contrast ? face.ink(dialLabel1.paint) : dialLabel1.paint
                                font.pixelSize: dialLabel1.px
                                font.bold: true
                                style: dialLabel1.contrast ? Text.Outline : Text.Normal
                                styleColor: "#161616"

                                transform: Scale {
                                    origin.x: dialGlyph1.width / 2
                                    xScale: Math.min(1, dialLabel1.limit / Math.max(1, dialGlyph1.width))
                                }

                            }

                        }

                        transform: Scale {
                            yScale: 1 - 0.87 * Math.pow(Math.sin(Math.PI * Math.pow(face.phase, index + 1)), 6)
                        }

                    }

                    Item {
                        property real x1: 40 + 165 * index
                        property real y1: 200
                        property real x2: 195 + 165 * index
                        property real y2: 200
                        property color stroke: "#505350"
                        property real weight: 2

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

                    Rectangle {
                        x: 40 + 165 * index
                        y: 192
                        width: 8
                        height: 16
                        color: "#15232b"
                    }

                    Rectangle {
                        x: 187 + 165 * index
                        y: 192
                        width: 8
                        height: 16
                        color: "#15232b"
                    }

                }

            }

            Item {
                id: dialLabel3

                property string value: face.dateText
                property real cx: 200
                property real cy: 65
                property real px: 23
                property color paint: "#ffc699"
                property real limit: 345
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel3.contrast
                    width: Math.min(dialLabel3.limit, dialGlyph3.width) + Math.max(4, dialLabel3.px * 0.12)
                    height: dialLabel3.px * 0.9
                    x: -width / 2
                    y: -dialLabel3.px * 0.65
                    radius: Math.max(3, dialLabel3.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph3

                    x: -width / 2
                    y: -height / 2 - dialLabel3.px * 0.21
                    text: dialLabel3.value
                    color: dialLabel3.contrast ? face.ink(dialLabel3.paint) : dialLabel3.paint
                    font.pixelSize: dialLabel3.px
                    font.bold: true
                    style: dialLabel3.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph3.width / 2
                        xScale: Math.min(1, dialLabel3.limit / Math.max(1, dialGlyph3.width))
                    }

                }

            }

            Item {
                property real x1: 127
                property real y1: 324
                property real x2: 273
                property real y2: 324
                property color stroke: "#ff6436"
                property real weight: 6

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

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel5

                property string value: face.timeText
                property real cx: 200
                property real cy: 195
                property real px: 65
                property color paint: "#d3d8e0"
                property real limit: 260
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel5.contrast
                    width: Math.min(dialLabel5.limit, dialGlyph5.width) + Math.max(4, dialLabel5.px * 0.12)
                    height: dialLabel5.px * 0.9
                    x: -width / 2
                    y: -dialLabel5.px * 0.65
                    radius: Math.max(3, dialLabel5.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph5

                    x: -width / 2
                    y: -height / 2 - dialLabel5.px * 0.21
                    text: dialLabel5.value
                    color: dialLabel5.contrast ? face.ink(dialLabel5.paint) : dialLabel5.paint
                    font.pixelSize: dialLabel5.px
                    font.bold: true
                    style: dialLabel5.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph5.width / 2
                        xScale: Math.min(1, dialLabel5.limit / Math.max(1, dialGlyph5.width))
                    }

                }

            }

            Item {
                property real x1: 132
                property real y1: 248
                property real x2: 268
                property real y2: 248
                property color stroke: "#303439"
                property real weight: 2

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

            Rectangle {
                property real cx: 132 + 136 * face.m / 59
                property real cy: 248
                property real r: 3
                property color paint: "#fda16b"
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

        }

    }

    MouseArea {
        anchors.fill: parent
        enabled: !face.idle
        preventStealing: false
        propagateComposedEvents: true
        onClicked: (mouse) => {
            mouse.accepted = false;
        }
        onDoubleClicked: (mouse) => {
            mouse.accepted = false;
        }
        onPressAndHold: face.artworkEnabled = !face.artworkEnabled
    }

}
