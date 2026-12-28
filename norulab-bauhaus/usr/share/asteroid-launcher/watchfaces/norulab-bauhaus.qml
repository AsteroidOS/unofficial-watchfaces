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
    readonly property int minute: instant.getMinutes()
    readonly property int hour24: instant.getHours()
    readonly property int hour: ampm ? (hour24 % 12 || 12) : hour24
    readonly property string hoursText: two(hour)
    readonly property string minutesText: two(minute)
    readonly property string meridiem: ampm ? " " + instant.toLocaleTimeString(Qt.locale(), "AP") : ""
    readonly property string timeText: hoursText + ":" + minutesText + meridiem
    readonly property string dateText: instant.toLocaleDateString(Qt.locale(), "d MMM")
    property real phase: 1
    readonly property real minuteRadius: 0.3475
    readonly property real minuteAngle: (minute - 7 * (1 - phase)) * Math.PI / 30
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

        key: "/org/asteroidos/watchfaces/norulab-bauhaus/artwork-enabled"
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
        color: face.idle ? "#000000" : "#fff1c9"
    }

    Item {
        id: dial

        width: Math.min(face.width, face.height)
        height: width
        anchors.centerIn: parent

        Item {
            anchors.fill: parent
            visible: !face.idle

            Shape {
                anchors.fill: parent
                visible: face.artworkEnabled

                ShapePath {
                    fillColor: "#ff512d"
                    strokeColor: "transparent"
                    startX: 0
                    startY: dial.height

                    PathLine {
                        x: dial.width
                        y: 0
                    }

                    PathLine {
                        x: dial.width
                        y: dial.height
                    }

                    PathLine {
                        x: 0
                        y: dial.height
                    }

                }

            }

            Rectangle {
                width: dial.width * 0.25
                height: width
                radius: width / 2
                color: "#ffb82b"
                border.width: face.artworkEnabled ? 0 : dial.width * 0.003
                border.color: "#aa16202b"
                antialiasing: true

                anchors {
                    centerIn: parent
                    horizontalCenterOffset: -dial.width * 0.2275
                    verticalCenterOffset: -dial.height * 0.2
                }

            }

            Text {
                id: hourDigits

                text: face.hoursText
                color: face.ink("#191919")
                style: face.artworkEnabled ? Text.Normal : Text.Outline
                styleColor: "#161616"

                anchors {
                    centerIn: parent
                    horizontalCenterOffset: -dial.width * 0.0775
                    verticalCenterOffset: -dial.height * 0.1
                }

                font {
                    family: "Noto Sans"
                    bold: true
                    pixelSize: Math.max(1, Math.round(dial.width * 0.4275))
                }

                // Intentionally condense the tall hour digits to preserve the original Bauhaus proportions.
                transform: Scale {
                    origin.x: hourDigits.width / 2
                    xScale: Math.min(1, dial.width * 0.455 / Math.max(1, hourDigits.width))
                }

            }

            Repeater {
                model: 60

                delegate: Item {
                    required property int index

                    anchors.fill: parent
                    rotation: index * 6

                    Rectangle {
                        width: Math.max(1, dial.width * (index % 5 ? 0.0025 : 0.01))
                        height: dial.height * (index % 5 ? 0.02 : 0.0475)
                        color: face.ink("#302721")
                        antialiasing: true

                        anchors {
                            horizontalCenter: parent.horizontalCenter
                            top: parent.top
                            topMargin: dial.height * 0.03
                        }

                    }

                }

            }

            Item {
                id: minuteHand

                anchors.fill: parent
                rotation: face.minuteAngle * 180 / Math.PI

                Rectangle {
                    width: dial.width * 0.021
                    height: dial.height * 0.35
                    color: face.artworkEnabled ? "#fff1c9" : "#aa15202a"
                    antialiasing: true

                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        bottom: parent.verticalCenter
                    }

                }

                Rectangle {
                    width: dial.width * 0.015
                    height: dial.height * face.minuteRadius
                    color: face.ink("#151719")
                    antialiasing: true

                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        bottom: parent.verticalCenter
                    }

                }

            }

            Rectangle {
                id: minuteDisc

                width: dial.width * 0.125
                height: width
                radius: width / 2
                color: "#151719"
                border.width: face.artworkEnabled ? 0 : dial.width * 0.003
                border.color: "#fff1c9"
                antialiasing: true

                anchors {
                    centerIn: parent
                    horizontalCenterOffset: dial.width * face.minuteRadius * Math.sin(face.minuteAngle)
                    verticalCenterOffset: -dial.height * face.minuteRadius * Math.cos(face.minuteAngle)
                }

                Text {
                    anchors.centerIn: parent
                    text: face.minutesText
                    color: "#fff7dd"

                    font {
                        family: "Noto Sans"
                        bold: true
                        pixelSize: Math.max(1, Math.round(dial.width * 0.0575))
                    }

                }

            }

            Rectangle {
                width: dial.width * 0.035
                height: width
                anchors.centerIn: parent
                radius: width / 2
                color: "#fff6d8"
                antialiasing: true
            }

            Text {
                id: dateLabel

                width: dial.width * 0.26
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                text: face.dateText + face.meridiem
                color: face.ink("#232427")
                style: face.artworkEnabled ? Text.Normal : Text.Outline
                styleColor: "#161616"

                // The date moves clear of the minute disc when it passes six.
                anchors {
                    centerIn: parent
                    horizontalCenterOffset: Math.cos(face.minuteAngle) < -0.84 ? dial.width * (Math.sin(face.minuteAngle) >= 0 ? -0.205 : 0.205) : 0
                    verticalCenterOffset: dial.height * 0.255
                }

                font {
                    family: "Noto Sans"
                    bold: true
                    pixelSize: Math.max(1, Math.round(dial.width * 0.05))
                }

            }

        }

        Item {
            width: parent.width
            height: parent.height
            visible: face.idle

            anchors {
                centerIn: parent
                horizontalCenterOffset: (face.minute % 3 - 1) * dial.width * 0.01
                verticalCenterOffset: (Math.floor(face.minute / 3) % 3 - 1) * dial.height * 0.01
            }

            Text {
                width: dial.width * 0.85
                horizontalAlignment: Text.AlignHCenter
                fontSizeMode: Text.HorizontalFit
                text: face.timeText
                color: "#d3d8e0"

                anchors {
                    centerIn: parent
                    verticalCenterOffset: -dial.height * 0.045
                }

                font {
                    family: "Noto Sans"
                    bold: true
                    pixelSize: Math.max(1, Math.round(dial.width * 0.15))
                }

            }

            Rectangle {
                id: minuteTrack

                width: dial.width * 0.34
                height: dial.height * 0.005
                color: "#303439"

                anchors {
                    centerIn: parent
                    verticalCenterOffset: dial.height * 0.12
                }

                Rectangle {
                    width: dial.width * 0.015
                    height: width
                    radius: width / 2
                    color: "#ff6242"
                    antialiasing: true

                    anchors {
                        verticalCenter: parent.verticalCenter
                        horizontalCenter: parent.horizontalCenter
                        horizontalCenterOffset: parent.width * (face.minute / 59 - 0.5)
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
