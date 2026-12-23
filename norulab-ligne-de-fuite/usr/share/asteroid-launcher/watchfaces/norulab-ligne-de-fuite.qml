// Copyright (c) 2026 Norulab
// SPDX-License-Identifier: MIT
import Nemo.Configuration
import QtQuick
import QtQuick.Shapes
import org.asteroid.controls

Item {
    id: face

    // The Settings host also loads a hidden instance without launcher context.
    readonly property bool idle: typeof displayAmbient !== "undefined" ? displayAmbient : false
    readonly property date instant: typeof wallClock !== "undefined" && wallClock ? wallClock.time : new Date()
    readonly property bool ampm: typeof use12H !== "undefined" && use12H ? Boolean(use12H.value) : false
    readonly property int m: instant.getMinutes()
    readonly property int hr: instant.getHours()
    readonly property int h: ampm ? (hr % 12 || 12) : hr
    readonly property string hoursText: two(h)
    readonly property string minutesText: two(m)
    readonly property string timeText: hoursText + ":" + minutesText
    readonly property string dateText: two(instant.getDate()) + " / " + two(instant.getMonth() + 1)
    property real phase: 1
    readonly property real q: Math.sin(Math.PI * phase)
    // Both the native settings row and the shortcut write this face-scoped preference.
    readonly property bool artworkEnabled: Boolean(artworkPreference.value)
    property Component settingsPage: artworkSettingsPage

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

    ConfigurationValue {
        id: artworkPreference

        key: "/org/asteroidos/watchfaces/norulab-ligne-de-fuite/artwork-enabled"
        defaultValue: false
    }

    Component {
        id: artworkSettingsPage

        Item {
            anchors.fill: parent

            LabeledSwitch {
                id: artworkSwitch

                // LabeledSwitch changes its own checked property on tap. Keep it
                // synchronized explicitly so that an external change remains visible.
                property bool initialized: false

                objectName: "artworkSwitch"
                width: parent.width
                height: Dims.l(25)
                anchors.centerIn: parent
                text: qsTr("Original artwork")
                Component.onCompleted: {
                    checked = Boolean(artworkPreference.value);
                    initialized = true;
                }
                onCheckedChanged: {
                    if (initialized && checked !== Boolean(artworkPreference.value))
                        artworkPreference.value = checked;

                }

                Connections {
                    function onValueChanged() {
                        artworkSwitch.checked = Boolean(artworkPreference.value);
                    }

                    target: artworkPreference
                }

            }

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

                    Item {
                        property real x1: 200
                        property real y1: 222
                        property real x2: index * 80 - 280
                        property real y2: 400
                        property color stroke: face.ink("#334bcc")
                        property real weight: 1.3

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

            }

            Repeater {
                model: 9

                delegate: Item {
                    required property int index

                    Item {
                        property real x1: 0
                        property real y1: 225 + 2.2 * index * index
                        property real x2: 400
                        property real y2: 225 + 2.2 * index * index
                        property color stroke: face.ink("#6b58cc")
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

            Item {
                property real x1: 28
                property real y1: 400
                property real x2: 177
                property real y2: 224
                property color stroke: "#ec4f97"
                property real weight: 3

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

            Item {
                property real x1: 222
                property real y1: 224
                property real x2: 372
                property real y2: 400
                property color stroke: "#28dae8"
                property real weight: 3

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

            Item {
                id: dialLabel5

                property string value: face.timeText
                property real cx: 200
                property real cy: 107
                property real px: 75
                property color paint: "#101334"
                property real limit: 248
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy
                visible: face.artworkEnabled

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
                id: dialLabel6

                property string value: face.timeText
                property real cx: 200
                property real cy: 103
                property real px: 75
                property color paint: "#8affff"
                property real limit: 248
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel6.contrast
                    width: Math.min(dialLabel6.limit, dialGlyph6.width) + Math.max(4, dialLabel6.px * 0.12)
                    height: dialLabel6.px * 0.9
                    x: -width / 2
                    y: -dialLabel6.px * 0.65
                    radius: Math.max(3, dialLabel6.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph6

                    x: -width / 2
                    y: -height / 2 - dialLabel6.px * 0.21
                    text: dialLabel6.value
                    color: dialLabel6.contrast ? face.ink(dialLabel6.paint) : dialLabel6.paint
                    font.pixelSize: dialLabel6.px
                    font.bold: true
                    style: dialLabel6.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph6.width / 2
                        xScale: Math.min(1, dialLabel6.limit / Math.max(1, dialGlyph6.width))
                    }

                }

            }

            Item {
                id: dialLabel7

                property string value: face.dateText
                property real cx: 200
                property real cy: 333
                property real px: 18
                property color paint: "#ffcddd"
                property real limit: 345
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel7.contrast
                    width: Math.min(dialLabel7.limit, dialGlyph7.width) + Math.max(4, dialLabel7.px * 0.12)
                    height: dialLabel7.px * 0.9
                    x: -width / 2
                    y: -dialLabel7.px * 0.65
                    radius: Math.max(3, dialLabel7.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph7

                    x: -width / 2
                    y: -height / 2 - dialLabel7.px * 0.21
                    text: dialLabel7.value
                    color: dialLabel7.contrast ? face.ink(dialLabel7.paint) : dialLabel7.paint
                    font.pixelSize: dialLabel7.px
                    font.bold: true
                    style: dialLabel7.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph7.width / 2
                        xScale: Math.min(1, dialLabel7.limit / Math.max(1, dialGlyph7.width))
                    }

                }

            }

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel8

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
                    visible: dialLabel8.contrast
                    width: Math.min(dialLabel8.limit, dialGlyph8.width) + Math.max(4, dialLabel8.px * 0.12)
                    height: dialLabel8.px * 0.9
                    x: -width / 2
                    y: -dialLabel8.px * 0.65
                    radius: Math.max(3, dialLabel8.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph8

                    x: -width / 2
                    y: -height / 2 - dialLabel8.px * 0.21
                    text: dialLabel8.value
                    color: dialLabel8.contrast ? face.ink(dialLabel8.paint) : dialLabel8.paint
                    font.pixelSize: dialLabel8.px
                    font.bold: true
                    style: dialLabel8.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph8.width / 2
                        xScale: Math.min(1, dialLabel8.limit / Math.max(1, dialGlyph8.width))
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
                property color paint: "#6ef4fb"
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
        onPressAndHold: artworkPreference.value = !face.artworkEnabled
    }

}
