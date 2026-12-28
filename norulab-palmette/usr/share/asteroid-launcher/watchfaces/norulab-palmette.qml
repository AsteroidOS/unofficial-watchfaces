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
    readonly property int h: ampm ? (hr % 12 || 12) : hr
    readonly property string dateText: two(instant.getDate()) + " / " + two(instant.getMonth() + 1)
    property real phase: 1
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
        if (!idle && visible && artworkEnabled)
            wake.restart();

    }
    onArtworkEnabledChanged: {
        wake.stop();
        phase = 1;
    }
    onVisibleChanged: {
        if (!visible) {
            wake.stop();
            phase = 1;
        }
    }

    ConfigurationValue {
        id: artworkPreference

        key: "/org/asteroidos/watchfaces/norulab-palmette/artwork-enabled"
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
        color: face.idle ? "#000000" : "#fff5db"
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

                Repeater {
                    id: artworkRays

                    model: face.artworkEnabled && !face.idle ? 64 : 0

                    delegate: Item {
                        required property int index

                        Item {
                            property real x1: 200
                            property real y1: 364
                            property real x2: 200 + 520 * Math.sin((index - 32) * Math.PI / 60)
                            property real y2: 364 - 520 * Math.cos((index - 32) * Math.PI / 60)
                            property color stroke: Math.abs(index - (70 * face.phase - 3)) < 3 ? "#c8a572" : index % 2 ? "#efdab6" : "#faebcb"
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

                }

            }

            Repeater {
                id: wallpaperRays

                model: !face.artworkEnabled && !face.idle ? 16 : 0

                delegate: Item {
                    required property int index

                    visible: !face.artworkEnabled

                    Item {
                        property real x1: 200
                        property real y1: 364
                        property real x2: 200 + 520 * Math.sin((index - 8) * Math.PI / 15)
                        property real y2: 364 - 520 * Math.cos((index - 8) * Math.PI / 15)
                        property color stroke: "#d7b97e"
                        property real weight: 1.5

                        x: x1
                        y: y1
                        rotation: Math.atan2(y2 - y1, x2 - x1) * 180 / Math.PI
                        transformOrigin: Item.TopLeft
                        opacity: 0.3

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

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 189
                property color paint: face.ink("#98733f")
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

            Repeater {
                model: 60

                delegate: Item {
                    required property int index

                    Item {
                        property real x1: 200 + 188 * Math.sin(index * Math.PI / 30)
                        property real y1: 200 - 188 * Math.cos(index * Math.PI / 30)
                        property real x2: 200 + (index % 5 ? 180 : 169) * Math.sin(index * Math.PI / 30)
                        property real y2: 200 - (index % 5 ? 180 : 169) * Math.cos(index * Math.PI / 30)
                        property color stroke: face.ink("#514131")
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

            Repeater {
                model: 4

                delegate: Item {
                    required property int index

                    Item {
                        id: dialLabel5

                        property string value: String(index ? index * 3 : 12)
                        property real cx: 200 + 143 * Math.sin(index * Math.PI / 2)
                        property real cy: 200 - 143 * Math.cos(index * Math.PI / 2)
                        property real px: 26
                        property color paint: "#263543"
                        property real limit: 345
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

                property string value: face.dateText
                property real cx: 200
                property real cy: 281
                property real px: 18
                property color paint: "#263543"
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

            Item {
                property real x1: 200 - 13 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real x2: 200 + 102 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y2: 200 - 102 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property color stroke: face.ink("#192f3c")
                property real weight: 13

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
                property real x1: 200 - 13 * Math.sin((face.m * 6) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.m * 6) * Math.PI / 180)
                property real x2: 200 + 151 * Math.sin((face.m * 6) * Math.PI / 180)
                property real y2: 200 - 151 * Math.cos((face.m * 6) * Math.PI / 180)
                property color stroke: face.ink("#bd3326")
                property real weight: 7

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
                property real cx: 200
                property real cy: 200
                property real r: 10
                property color paint: "#c28a4b"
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

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                property real x1: 200 - 13 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real x2: 200 + 105 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y2: 200 - 105 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property color stroke: "#d6dbe2"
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

            Item {
                property real x1: 200 - 13 * Math.sin((face.m * 6) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.m * 6) * Math.PI / 180)
                property real x2: 200 + 138 * Math.sin((face.m * 6) * Math.PI / 180)
                property real y2: 200 - 138 * Math.cos((face.m * 6) * Math.PI / 180)
                property color stroke: "#efc78d"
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

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 6
                property color paint: "#d6dbe2"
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

            Repeater {
                model: 4

                delegate: Item {
                    required property int index

                    Rectangle {
                        property real cx: 200 + 158 * Math.sin(index * Math.PI / 2)
                        property real cy: 200 - 158 * Math.cos(index * Math.PI / 2)
                        property real r: 3
                        property color paint: "#a6a6a6"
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
