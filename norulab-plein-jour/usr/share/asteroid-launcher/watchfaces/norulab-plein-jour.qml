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

        key: "/org/asteroidos/watchfaces/norulab-plein-jour/artwork-enabled"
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
        color: face.idle ? "#000000" : "#f1f0e2"
    }

    Item {
        anchors.centerIn: parent
        width: 400
        height: 400
        scale: Math.min(face.width, face.height) / 400

        Item {
            visible: !face.idle

            Item {
                x: 200
                y: 200
                rotation: (face.hr + face.m / 60 - 12) * 15 - 0.65 * (1 - face.phase) * 180 / Math.PI
                transformOrigin: Item.TopLeft

                Rectangle {
                    property real cx: 0
                    property real cy: 0
                    property real r: 173
                    property color paint: "#18221f"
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
                    visible: face.artworkEnabled
                }

                Shape {
                    visible: face.artworkEnabled

                    ShapePath {
                        fillColor: "#f1f0e2"
                        strokeColor: "transparent"
                        strokeWidth: 0

                        PathSvg {
                            path: "M -170,0 A 170,170 0 0 1 170,0 Z"
                        }

                    }

                }

                Rectangle {
                    property real cx: 0
                    property real cy: 0
                    property real r: 173
                    property color paint: "#e6e8df"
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

                Shape {
                    visible: !face.artworkEnabled
                    opacity: 0.18

                    ShapePath {
                        fillColor: "#e6e8df"
                        strokeWidth: -1

                        PathSvg {
                            path: "M -170,0 A 170,170 0 0 1 170,0 Z"
                        }

                    }

                }

                Rectangle {
                    property real cx: 0
                    property real cy: -135
                    property real r: 15
                    property color paint: face.ink("#18221f")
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
                    property real cx: 0
                    property real cy: 135
                    property real r: 15
                    property color paint: "#fff9ec"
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
                    property real cx: 7
                    property real cy: 130
                    property real r: 14
                    property color paint: "#18221f"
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

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 112
                property color paint: "#f1f0e2"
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
                visible: face.artworkEnabled
            }

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 112
                property color paint: face.ink("#18221f")
                property real weight: 3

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

            Item {
                id: dialLabel8

                property string value: face.timeText
                property real cx: 200
                property real cy: 194
                property real px: 61
                property color paint: "#18221f"
                property real limit: 200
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
                id: dialLabel9

                property string value: face.dateText
                property real cx: 200
                property real cy: 245
                property real px: 18
                property color paint: "#18221f"
                property real limit: 345
                property bool contrast: !face.artworkEnabled && !face.idle

                x: cx
                y: cy

                // A small translucent contrast plate keeps digits readable on bright and busy wallpapers.
                Rectangle {
                    visible: dialLabel9.contrast
                    width: Math.min(dialLabel9.limit, dialGlyph9.width) + Math.max(4, dialLabel9.px * 0.12)
                    height: dialLabel9.px * 0.9
                    x: -width / 2
                    y: -dialLabel9.px * 0.65
                    radius: Math.max(3, dialLabel9.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph9

                    x: -width / 2
                    y: -height / 2 - dialLabel9.px * 0.21
                    text: dialLabel9.value
                    color: dialLabel9.contrast ? face.ink(dialLabel9.paint) : dialLabel9.paint
                    font.pixelSize: dialLabel9.px
                    font.bold: true
                    style: dialLabel9.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph9.width / 2
                        xScale: Math.min(1, dialLabel9.limit / Math.max(1, dialGlyph9.width))
                    }

                }

            }

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel10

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
                    visible: dialLabel10.contrast
                    width: Math.min(dialLabel10.limit, dialGlyph10.width) + Math.max(4, dialLabel10.px * 0.12)
                    height: dialLabel10.px * 0.9
                    x: -width / 2
                    y: -dialLabel10.px * 0.65
                    radius: Math.max(3, dialLabel10.px * 0.07)
                    color: "#a4131c25"
                }

                Text {
                    id: dialGlyph10

                    x: -width / 2
                    y: -height / 2 - dialLabel10.px * 0.21
                    text: dialLabel10.value
                    color: dialLabel10.contrast ? face.ink(dialLabel10.paint) : dialLabel10.paint
                    font.pixelSize: dialLabel10.px
                    font.bold: true
                    style: dialLabel10.contrast ? Text.Outline : Text.Normal
                    styleColor: "#161616"

                    transform: Scale {
                        origin.x: dialGlyph10.width / 2
                        xScale: Math.min(1, dialLabel10.limit / Math.max(1, dialGlyph10.width))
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
                property color paint: "#faf4dc"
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
