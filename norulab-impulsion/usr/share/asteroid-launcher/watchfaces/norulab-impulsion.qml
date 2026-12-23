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

        key: "/org/asteroidos/watchfaces/norulab-impulsion/artwork-enabled"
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
        color: face.idle ? "#000000" : "#080d26"
    }

    Item {
        anchors.centerIn: parent
        width: 400
        height: 400
        scale: Math.min(face.width, face.height) / 400

        Item {
            visible: !face.idle

            // Four fixed native paths; wake animates position and the pulse, not path geometry.
            Shape {
                x: (1 - face.phase) * -5
                y: face.q * -4

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#ff527e"
                    strokeWidth: 2

                    PathSvg {
                        path: "M 0,210.0 L 4,210.134 L 8,210.529 L 12,211.161 L 16,211.99 L 20,212.964 L 24,214.021 L 28,215.091 L 32,216.1 L 36,216.973 L 40,217.64 L 44,218.035 L 48,218.106 L 52,217.812 L 56,217.127 L 60,216.044 L 64,214.574 L 68,212.747 L 72,210.611 L 76,208.228 L 80,205.68 L 84,203.055 L 88,200.453 L 92,197.975 L 96,195.726 L 100,193.804 L 104,192.3 L 108,191.291 L 112,190.84 L 116,190.992 L 120,191.767 L 124,193.167 L 128,195.167 L 132,197.722 L 136,200.764 L 140,204.205 L 144,207.94 L 148,211.852 L 152,215.814 L 156,219.695 L 160,223.363 L 164,226.692 L 168,229.566 L 172,231.884 L 176,233.56 L 180,234.532 L 184,234.761 L 188,234.234 L 192,232.961 L 196,230.983 L 200,228.36 L 204,225.177 L 208,221.539 L 212,217.564 L 216,213.382 L 220,209.13 L 224,204.948 L 228,200.968 L 232,197.318 L 236,194.112 L 240,191.446 L 244,189.398 L 248,188.022 L 252,187.348 L 256,187.381 L 260,188.103 L 264,189.469 L 268,191.417 L 272,193.861 L 276,196.705 L 280,199.839 L 284,203.145 L 288,206.506 L 292,209.806 L 296,212.933 L 300,215.789 L 304,218.289 L 308,220.365 L 312,221.968 L 316,223.07 L 320,223.662 L 324,223.757 L 328,223.388 L 332,222.604 L 336,221.467 L 340,220.052 L 344,218.443 L 348,216.724 L 352,214.981 L 356,213.297 L 360,211.746 L 364,210.39 L 368,209.28 L 372,208.451 L 376,207.92 L 380,207.69 L 384,207.743 L 388,208.051 L 392,208.568 L 396,209.239 L 400,210.0"
                    }

                }

            }

            Shape {
                x: (1 - face.phase) * 5
                y: face.q * 4

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#b64b9d"
                    strokeWidth: 2

                    PathSvg {
                        path: "M 0,210.0 L 4,210.785 L 8,211.546 L 12,212.214 L 16,212.724 L 20,213.018 L 24,213.052 L 28,212.793 L 32,212.223 L 36,211.342 L 40,210.167 L 44,208.731 L 48,207.084 L 52,205.289 L 56,203.42 L 60,201.561 L 64,199.798 L 68,198.222 L 72,196.917 L 76,195.962 L 80,195.425 L 84,195.36 L 88,195.804 L 92,196.775 L 96,198.27 L 100,200.265 L 104,202.716 L 108,205.557 L 112,208.707 L 116,212.067 L 120,215.527 L 124,218.972 L 128,222.279 L 132,225.328 L 136,228.007 L 140,230.21 L 144,231.849 L 148,232.851 L 152,233.166 L 156,232.767 L 160,231.651 L 164,229.841 L 168,227.384 L 172,224.35 L 176,220.831 L 180,216.937 L 184,212.791 L 188,208.527 L 192,204.282 L 196,200.195 L 200,196.399 L 204,193.018 L 208,190.161 L 212,187.919 L 216,186.361 L 220,185.534 L 224,185.459 L 228,186.13 L 232,187.517 L 236,189.564 L 240,192.194 L 244,195.313 L 248,198.808 L 252,202.557 L 256,206.433 L 260,210.304 L 264,214.043 L 268,217.533 L 272,220.664 L 276,223.346 L 280,225.506 L 284,227.092 L 288,228.074 L 292,228.446 L 296,228.223 L 300,227.444 L 304,226.163 L 308,224.454 L 312,222.403 L 316,220.103 L 320,217.655 L 324,215.159 L 328,212.713 L 332,210.407 L 336,208.319 L 340,206.516 L 344,205.047 L 348,203.944 L 352,203.221 L 356,202.874 L 360,202.881 L 364,203.204 L 368,203.792 L 372,204.584 L 376,205.51 L 380,206.498 L 384,207.474 L 388,208.37 L 392,209.122 L 396,209.679 L 400,210.0"
                    }

                }

            }

            Shape {
                x: (1 - face.phase) * -5
                y: face.q * -4

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#6955a1"
                    strokeWidth: 2

                    PathSvg {
                        path: "M 0,210.0 L 4,210.133 L 8,209.996 L 12,209.592 L 16,208.936 L 20,208.062 L 24,207.017 L 28,205.858 L 32,204.656 L 36,203.483 L 40,202.417 L 44,201.533 L 48,200.902 L 52,200.587 L 56,200.636 L 60,201.087 L 64,201.958 L 68,203.249 L 72,204.942 L 76,206.999 L 80,209.366 L 84,211.968 L 88,214.722 L 92,217.529 L 96,220.286 L 100,222.886 L 104,225.224 L 108,227.199 L 112,228.72 L 116,229.711 L 120,230.112 L 124,229.883 L 128,229.007 L 132,227.488 L 136,225.357 L 140,222.665 L 144,219.487 L 148,215.916 L 152,212.061 L 156,208.045 L 160,203.997 L 164,200.053 L 168,196.343 L 172,192.994 L 176,190.122 L 180,187.826 L 184,186.188 L 188,185.266 L 192,185.095 L 196,185.684 L 200,187.017 L 204,189.05 L 208,191.717 L 212,194.93 L 216,198.582 L 220,202.553 L 224,206.71 L 228,210.918 L 232,215.039 L 236,218.941 L 240,222.501 L 244,225.609 L 248,228.174 L 252,230.122 L 256,231.406 L 260,232.001 L 264,231.905 L 268,231.144 L 272,229.764 L 276,227.832 L 280,225.432 L 284,222.665 L 288,219.637 L 292,216.465 L 296,213.262 L 300,210.141 L 304,207.205 L 308,204.548 L 312,202.248 L 316,200.365 L 320,198.94 L 324,197.997 L 328,197.534 L 332,197.535 L 336,197.962 L 340,198.763 L 344,199.873 L 348,201.217 L 352,202.714 L 356,204.28 L 360,205.834 L 364,207.3 L 368,208.61 L 372,209.708 L 376,210.554 L 380,211.12 L 384,211.398 L 388,211.395 L 392,211.133 L 396,210.651 L 400,210.0"
                    }

                }

            }

            Shape {
                x: (1 - face.phase) * 5
                y: face.q * 4

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: "#4c90db"
                    strokeWidth: 2

                    PathSvg {
                        path: "M 0,210.0 L 4,209.26 L 8,208.452 L 12,207.647 L 16,206.915 L 20,206.323 L 24,205.934 L 28,205.8 L 32,205.961 L 36,206.443 L 40,207.256 L 44,208.391 L 48,209.823 L 52,211.511 L 56,213.397 L 60,215.41 L 64,217.468 L 68,219.483 L 72,221.364 L 76,223.018 L 80,224.359 L 84,225.309 L 88,225.801 L 92,225.784 L 96,225.227 L 100,224.115 L 104,222.459 L 108,220.289 L 112,217.657 L 116,214.634 L 120,211.309 L 124,207.787 L 128,204.182 L 132,200.617 L 136,197.213 L 140,194.095 L 144,191.376 L 148,189.16 L 152,187.534 L 156,186.568 L 160,186.308 L 164,186.778 L 168,187.974 L 172,189.869 L 176,192.412 L 180,195.525 L 184,199.114 L 188,203.065 L 192,207.252 L 196,211.539 L 200,215.788 L 204,219.86 L 208,223.624 L 212,226.959 L 216,229.758 L 220,231.934 L 224,233.423 L 228,234.182 L 232,234.196 L 236,233.476 L 240,232.055 L 244,229.993 L 248,227.37 L 252,224.283 L 256,220.844 L 260,217.175 L 264,213.403 L 268,209.655 L 272,206.054 L 276,202.715 L 280,199.74 L 284,197.213 L 288,195.202 L 292,193.752 L 296,192.885 L 300,192.604 L 304,192.887 L 308,193.692 L 312,194.962 L 316,196.622 L 320,198.585 L 324,200.76 L 328,203.049 L 332,205.356 L 336,207.589 L 340,209.665 L 344,211.511 L 348,213.071 L 352,214.302 L 356,215.182 L 360,215.703 L 364,215.878 L 368,215.735 L 372,215.317 L 376,214.678 L 380,213.883 L 384,213.001 L 388,212.104 L 392,211.263 L 396,210.543 L 400,210.0"
                    }

                }

            }

            Item {
                property real x1: 84 + 232 * face.m / 59
                property real y1: 163
                property real x2: 84 + 232 * face.m / 59
                property real y2: 251
                property color stroke: "#ff6699"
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
                property real cx: 84 + 232 * face.m / 59
                property real cy: 209
                property real r: 6 + face.q * 13
                property color paint: "#fb617f"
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
                id: dialLabel3

                property string value: face.hoursText
                property real cx: 200
                property real cy: 107
                property real px: 117
                property color paint: "#e3efff"
                property real limit: 170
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

                property string value: face.minutesText
                property real cx: 84 + 232 * face.m / 59
                property real cy: 282
                property real px: 57
                property color paint: "#64eff6"
                property real limit: 91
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

                property string value: face.dateText
                property real cx: 200
                property real cy: 347
                property real px: 19
                property color paint: "#e4faff"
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

        Item {
            visible: face.idle
            x: (face.m % 3 - 1) * 4
            y: (Math.floor(face.m / 3) % 3 - 1) * 4

            Item {
                id: dialLabel6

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
                property color paint: "#64eff6"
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
