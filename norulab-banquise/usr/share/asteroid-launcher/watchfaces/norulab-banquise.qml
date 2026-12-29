// SPDX-FileCopyrightText: 2026 Norulab <github.com/Norulab>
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
    readonly property string meridiem: ampm ? " " + instant.toLocaleTimeString(Qt.locale(), "AP") : ""
    readonly property int h: ampm ? (hr % 12 || 12) : hr
    readonly property string hoursText: two(h)
    readonly property string minutesText: two(m)
    readonly property string timeText: hoursText + ":" + minutesText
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

        key: "/org/asteroidos/watchfaces/norulab-banquise/artwork-enabled"
        defaultValue: true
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
                height: parent.height * 0.25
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

                Rectangle {
                    property real cx: 295
                    property real cy: 136
                    property real r: 36 + face.q * 2
                    property color paint: "#ffe8be"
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

            Rectangle {
                property real cx: 295
                property real cy: 136
                property real r: 36 + face.q * 2
                property color paint: "#ffe8be"
                property real weight: 2

                x: cx - r
                y: cy - r
                width: 2 * r
                height: width
                radius: r
                color: weight > 0 ? "transparent" : paint
                border.width: weight > 0 ? weight : (!face.artworkEnabled && !face.idle ? 1.2 : 0)
                border.color: weight > 0 ? paint : "#aa16202b"
                antialiasing: true
                visible: !face.artworkEnabled
            }

            Item {
                property real x1: 0
                property real y1: 203
                property real x2: 400
                property real y2: 203
                property color stroke: "#beefff"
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
                id: dialLabel4

                property string value: face.hoursText
                property real cx: 119
                property real cy: 122
                property real px: 87
                property color paint: "#ffffff"
                property real limit: 118
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel4.contrast
                    width: Math.min(dialLabel4.limit, dialGlyph4.width) + Math.max(4, dialLabel4.px * 0.12)
                    height: dialLabel4.px * 0.9
                    x: -width / 2
                    y: -dialLabel4.px * 0.65
                    radius: Math.max(3, dialLabel4.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph4

                    x: -width / 2
                    y: -height / 2 - dialLabel4.px * 0.21
                    text: dialLabel4.value
                    color: dialLabel4.contrast ? face.ink(dialLabel4.paint) : dialLabel4.paint
                    font.pixelSize: dialLabel4.px
                    font.bold: true
                    style: dialLabel4.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph4.width / 2
                        xScale: Math.min(1, dialLabel4.limit / Math.max(1, dialGlyph4.width))
                    }

                }

            }

            Item {
                id: dialLabel5

                property string value: face.minutesText + face.meridiem
                property real cx: 277
                property real cy: 278
                property real px: 86
                property color paint: "#ffffff"
                property real limit: 120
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
                x: 112
                y: 234 + face.m * 0.88 + face.q * 7
                rotation: (0.27 + face.q * 0.4) * 180 / Math.PI
                transformOrigin: Item.TopLeft

                Shape {
                    ShapePath {
                        fillColor: "#071027"
                        strokeColor: "#d9faff"
                        strokeWidth: face.artworkEnabled ? -1 : 1.8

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

                Rectangle {
                    property real cx: 20
                    property real cy: -3
                    property real r: 3
                    property color paint: "#ffffff"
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

            Repeater {
                model: 3

                delegate: Item {
                    required property int index

                    Rectangle {
                        property real cx: 160 + index * 9
                        property real cy: 244 - index * 10 - face.phase * 12
                        property real r: 2 + index
                        property color paint: "#b4e6f4"
                        property real weight: 1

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

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel8

                property string value: face.timeText + face.meridiem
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
                property color paint: "#aeddf7"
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
