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

        key: "/org/asteroidos/watchfaces/norulab-balise/artwork-enabled"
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
        color: face.idle ? "#000000" : "#0c182b"
    }

    Item {
        anchors.centerIn: parent
        width: 400
        height: 400
        scale: Math.min(face.width, face.height) / 400

        Item {
            visible: !face.idle

            Repeater {
                model: 4

                delegate: Item {
                    required property int index

                    Rectangle {
                        property real cx: 200
                        property real cy: 200
                        property real r: (index + 1) * 41
                        property color paint: face.ink("#22556a")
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

            Item {
                property real x1: 200
                property real y1: 32
                property real x2: 200
                property real y2: 368
                property color stroke: face.ink("#22556a")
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

            Item {
                property real x1: 32
                property real y1: 200
                property real x2: 368
                property real y2: 200
                property color stroke: face.ink("#22556a")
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

            Repeater {
                model: 60

                delegate: Item {
                    required property int index

                    Item {
                        property real x1: 200 + 188 * Math.sin(index * Math.PI / 30)
                        property real y1: 200 - 188 * Math.cos(index * Math.PI / 30)
                        property real x2: 200 + (index % 5 ? 180 : 169) * Math.sin(index * Math.PI / 30)
                        property real y2: 200 - (index % 5 ? 180 : 169) * Math.cos(index * Math.PI / 30)
                        property color stroke: face.ink("#65ced0")
                        property real weight: index % 5 ? 1 : 4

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
            // The static sweep trail rotates as one item.

            Item {
                width: 400
                height: 400
                rotation: face.m * 6 - 165 * (1 - face.phase)

                Repeater {
                    model: 50

                    delegate: Item {
                        required property int index

                        Item {
                            property real x1: 200 - 13 * Math.sin((index - 49) * Math.PI / 180)
                            property real y1: 200 + 13 * Math.cos((index - 49) * Math.PI / 180)
                            property real x2: 200 + 163 * Math.sin((index - 49) * Math.PI / 180)
                            property real y2: 200 - 163 * Math.cos((index - 49) * Math.PI / 180)
                            property color stroke: "#5bfefa"
                            property real weight: 3

                            x: x1
                            y: y1
                            rotation: Math.atan2(y2 - y1, x2 - x1) * 180 / Math.PI
                            transformOrigin: Item.TopLeft
                            opacity: 0.01 + index * 0.008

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

            }

            Item {
                property real x1: 200 - 13 * Math.sin((face.m * 6 - 165 * (1 - face.phase)) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.m * 6 - 165 * (1 - face.phase)) * Math.PI / 180)
                property real x2: 200 + 164 * Math.sin((face.m * 6 - 165 * (1 - face.phase)) * Math.PI / 180)
                property real y2: 200 - 164 * Math.cos((face.m * 6 - 165 * (1 - face.phase)) * Math.PI / 180)
                property color stroke: face.ink("#9afffa")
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

            Rectangle {
                x: 63
                y: 155
                width: 274
                height: 90
                color: "#0c182b"
                opacity: face.artworkEnabled ? 1 : 0.65
            }

            Item {
                id: dialLabel7

                property string value: face.timeText
                property real cx: 200
                property real cy: 200
                property real px: 84
                property color paint: "#ecfbff"
                property real limit: 263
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

            Item {
                id: dialLabel8

                property string value: face.dateText
                property real cx: 200
                property real cy: 297
                property real px: 23
                property color paint: "#75e0df"
                property real limit: 345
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

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel9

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
                property color paint: "#56dada"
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
