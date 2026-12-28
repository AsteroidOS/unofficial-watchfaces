// SPDX-FileCopyrightText: 2026 Norulab <github.com/Norulab>
// SPDX-License-Identifier: MIT
import Nemo.Configuration
import QtQuick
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

        key: "/org/asteroidos/watchfaces/norulab-motel-59/artwork-enabled"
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
        color: face.idle ? "#000000" : "#190c2d"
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
                            color: "#190c2d"
                        }

                        GradientStop {
                            position: 1
                            color: "#440d39"
                        }

                    }

                }

            }

            Item {
                x: 200
                y: 200
                // Tilt the sign so the neon bars rise from left to right.
                rotation: -17
                transformOrigin: Item.TopLeft

                Repeater {
                    model: 2

                    delegate: Item {
                        required property int index

                        Item {
                            property real x1: -157
                            property real y1: 65 * (index * 2 - 1)
                            property real x2: 157
                            property real y2: 65 * (index * 2 - 1)
                            property color stroke: index === 0 ? "#ff307d" : "#13f4da"
                            property real weight: 4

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
                            x: (index * 2 - 1) * 80
                            y: (index * 2 - 1) * 119

                            Repeater {
                                model: 4

                                delegate: Item {
                                    required property int index

                                    Item {
                                        property real x1: Math.sin(index * Math.PI / 4) * (index % 2 ? 13 : 24) * (1 + face.q * 0.5)
                                        property real y1: Math.cos(index * Math.PI / 4) * (index % 2 ? 13 : 24) * (1 + face.q * 0.5)
                                        property real x2: -Math.sin(index * Math.PI / 4) * (index % 2 ? 13 : 24) * (1 + face.q * 0.5)
                                        property real y2: -Math.cos(index * Math.PI / 4) * (index % 2 ? 13 : 24) * (1 + face.q * 0.5)
                                        property color stroke: "#fff0c1"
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

                                }

                            }

                        }

                    }

                }

                Item {
                    Item {
                        id: dialLabel3

                        property string value: face.hoursText
                        property real cx: -78
                        property real cy: 0
                        property real px: 106
                        property color paint: "#ff659a"
                        property real limit: 139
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
                        id: dialLabel4

                        property string value: ":"
                        property real cx: 0
                        property real cy: 0
                        property real px: 70
                        property color paint: "#fff3d4"
                        property real limit: 345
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

                        property string value: face.minutesText
                        property real cx: 78
                        property real cy: 0
                        property real px: 106
                        property color paint: "#56f9ec"
                        property real limit: 139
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

                }

            }

            Item {
                id: dialLabel6

                property string value: face.dateText + face.meridiem
                property real cx: 200
                property real cy: 339
                property real px: 20
                property color paint: "#ffdfce"
                property real limit: 345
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

        }

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel7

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
                property color paint: "#ff65ae"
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
