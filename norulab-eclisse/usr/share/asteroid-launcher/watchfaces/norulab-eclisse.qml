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

        key: "/org/asteroidos/watchfaces/norulab-eclisse/artwork-enabled"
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
        color: face.idle ? "#000000" : "#071a34"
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
                    x: 8
                    y: 8
                    width: 384
                    height: 384
                    radius: 192

                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#0f3451"
                        }

                        GradientStop {
                            position: 1
                            color: "#020d22"
                        }

                    }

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
                        property color stroke: face.ink("#d7bc96")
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
                        x: 200
                        y: 200
                        rotation: (index + 0.5) * 90
                        transformOrigin: Item.TopLeft

                        Shape {
                            ShapePath {
                                strokeWidth: -1

                                PathSvg {
                                    path: "M -20,-171 L 20,-171 L 7,-51 L -7,-51 Z"
                                }

                                fillGradient: LinearGradient {
                                    x1: 0
                                    y1: -176
                                    x2: 0
                                    y2: -51

                                    GradientStop {
                                        position: 0
                                        color: "#be815c"
                                    }

                                    GradientStop {
                                        position: 1
                                        color: "#ffe2a8"
                                    }

                                }

                            }

                        }

                        Rectangle {
                            property real cx: 0
                            property real cy: -153
                            property real r: 9
                            property color paint: "#704031"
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
                            property real cy: -153
                            property real r: 6
                            property color paint: "#b0154c"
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

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 62
                property color paint: "#07162f"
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
                property real r: 62
                property color paint: "#ccaa80"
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

            Rectangle {
                property real cx: 200
                property real cy: 295
                property real r: 49
                property color paint: "#0d2134"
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
                property real cy: 295
                property real r: 46
                property color paint: "#fbdf9b"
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
                model: 3

                delegate: Item {
                    required property int index

                    Item {
                        property real x1: 200
                        property real y1: 295
                        property real x2: 200 + 40 * Math.sin(index * 2 * Math.PI / 3 + Math.sin(6 * Math.PI * face.phase) * (1 - face.phase))
                        property real y2: 295 + 40 * Math.cos(index * 2 * Math.PI / 3 + Math.sin(6 * Math.PI * face.phase) * (1 - face.phase))
                        property color stroke: "#d8a574"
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

            Rectangle {
                property real cx: 200
                property real cy: 295
                property real r: 7
                property color paint: "#da4562"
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

            Item {
                id: dialLabel10

                property string value: face.dateText
                property real cx: 200
                property real cy: 102
                property real px: 17
                property color paint: "#ffe7c0"
                property real limit: 345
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
                property real x1: 200 - 13 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y1: 200 + 13 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real x2: 200 + 113 * Math.sin((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property real y2: 200 - 113 * Math.cos((face.h * 30 + face.m * 0.5) * Math.PI / 180)
                property color stroke: face.ink("#efcf92")
                property real weight: 11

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
                property color stroke: face.ink("#d9faff")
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

            Rectangle {
                property real cx: 200
                property real cy: 200
                property real r: 9
                property color paint: "#aa855d"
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
                property color stroke: "#f0ddba"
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
