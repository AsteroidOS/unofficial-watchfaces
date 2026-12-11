// SPDX-FileCopyrightText: Image Credit Wikimedia Commons https://commons.wikimedia.org/wiki/File:Deutsche_Bundesbahn.svg
// SPDX-FileCopyrightText: 2026 lilywho <github.com/lillywho>
// SPDX-FileCopyrightText: 2018 Timo Könnecke <github.com/moWerk>
// SPDX-FileCopyrightText: 2017 Mario Kicherer <dev@kicherer.org>
// SPDX-FileCopyrightText: 2016 Sylvia van Os <iamsylvie@openmailbox.org>
// SPDX-FileCopyrightText: 2015 Florent Revest <revestflo@gmail.com>
// SPDX-FileCopyrightText: 2012 Vasiliy Sorokin <sorokin.vasiliy@gmail.com>
// SPDX-FileCopyrightText: 2012 Aleksey Mikhailichenko <a.v.mich@gmail.com>
// SPDX-FileCopyrightText: 2012 Arto Jalkanen <ajalkane@gmail.com>
// SPDX-License-Identifier: LGPL-2.1-or-later
// analog-railway — inspired by analog-precision by Mario Kicherer
// Homage to classic European railway service clocks. Canvas-drawn
// polygon hands with a signature red second arm carrying a circle arc.

import QtQuick

Item {
    id: root

    property real radian: 0.01745
    property real maxSize: Math.min(width, height)
    property real pi: 3.14159 //let's not calculate that at every op, on a smartwatch with limited battery life
	property real myBlack: Qt.rgba(0, 0, 0, 1)
	property string imgPath: "../watchfaces-img/analog-railway-fullscreen-"
    anchors.fill: parent
    Component.onCompleted: {
        var hour = wallClock.time.getHours();
        var minute = wallClock.time.getMinutes();
        var second = wallClock.time.getSeconds();
        secondHand.second = second;
        secondHand.requestPaint();
        minuteHand.minute = minute;
        hourHand.minute = minute;
        minuteHand.requestPaint();
        hourHand.hour = hour;
        hourHand.requestPaint();
    }

    Item {
        id: faceBox

        width: root.maxSize
        height: root.maxSize
        anchors.centerIn: parent

        // background circle — static, paints once only
        Canvas {
			visible: !displayAmbient
            anchors.fill: parent
            antialiasing: true
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.shadowColor = Qt.rgba(0, 0, 0, 0.75);
                ctx.shadowOffsetX = 0;
                ctx.shadowOffsetY = 0;
                ctx.shadowBlur = 12;
                ctx.fillStyle = Qt.rgba(1, 1, 1, 1);
                ctx.beginPath();
                ctx.arc(parent.height / 2, parent.width / 2, parent.width , 0 * radian, 360 * radian, false);
                ctx.fill();
                ctx.closePath();
            }
        }

        // hour strokes — static, paints once only
        Canvas {
			visible: !displayAmbient
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.lineWidth = parent.width * 0.034;
                ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.9);
                ctx.translate(parent.width / 2, parent.height / 2);
                for (var i = 0; i < 4; i++) {
                    ctx.beginPath();
                    ctx.moveTo(0, height * 0.35);
                    ctx.lineTo(0, height);
                    ctx.stroke();
                    ctx.rotate(pi / 2);
                }
            }
        }

        // 5min strokes — static, paints once only
        Canvas {
			visible: !displayAmbient
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.lineWidth = parent.width * 0.034;
                ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.9);
                ctx.translate(parent.width / 2, parent.height / 2);
                for (var i = 0; i < 12; i++) {
                    ctx.beginPath();
                    ctx.moveTo(0, height);
                    ctx.lineTo(0, height * 0.4);
                    ctx.stroke();
                    ctx.rotate(pi / 6);
                }
            }
        }

        // minute strokes — static, paints once only
        Canvas {
			visible: !displayAmbient
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.lineWidth = parent.width * 0.02;
                ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.9);
                ctx.translate(parent.width / 2, parent.height / 2);
                for (var i = 0; i < 60; i++) {
                    if ((i % 5) !== 0) {
                        ctx.beginPath();
                        ctx.moveTo(0, height);
                        ctx.lineTo(0, height * 0.45);
                        ctx.stroke();
                    }
                    ctx.rotate(pi / 30);
                }
            }
        }

        // ambient hour strokes — static, paints once only
        Canvas {
			visible: displayAmbient
			anchors.fill: parent
			renderStrategy: Canvas.Cooperative
			onPaint: {
				var ctx = getContext("2d");
				ctx.lineWidth = parent.width * 0.034;
				ctx.strokeStyle = "white";
				ctx.translate(parent.width / 2, parent.height / 2);
				for (var i = 0; i < 4; i++) {
					ctx.beginPath();
					ctx.moveTo(0, height * 0.35);
					ctx.lineTo(0, height);
					ctx.stroke();
					ctx.rotate(pi / 2);
				}
			}
		}

		// ambient 5min strokes — static, paints once only
		Canvas {
			visible: displayAmbient
			anchors.fill: parent
			renderStrategy: Canvas.Cooperative
			onPaint: {
				var ctx = getContext("2d");
				ctx.lineWidth = parent.width * 0.034;
				ctx.strokeStyle = "white";
				ctx.translate(parent.width / 2, parent.height / 2);
				for (var i = 0; i < 12; i++) {
					ctx.beginPath();
					ctx.moveTo(0, height);
					ctx.lineTo(0, height * 0.4);
					ctx.stroke();
					ctx.rotate(pi / 6);
				}
			}
		}

		// ambient minute strokes — static, paints once only
		Canvas {
			visible: displayAmbient
			anchors.fill: parent
			renderStrategy: Canvas.Cooperative
			onPaint: {
				var ctx = getContext("2d");
				ctx.lineWidth = parent.width * 0.02;
				ctx.strokeStyle = "white";
				ctx.translate(parent.width / 2, parent.height / 2);
				for (var i = 0; i < 60; i++) {
					if ((i % 5) !== 0) {
						ctx.beginPath();
						ctx.moveTo(0, height);
						ctx.lineTo(0, height * 0.45);
						ctx.stroke();
					}
					ctx.rotate(pi / 30);
				}
			}
		}

        Canvas {
            id: hourHand

            property real hour: 0
            property real minute: 0
			visible: !displayAmbient
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.shadowColor = Qt.rgba(0, 0, 0, 0.5);
                ctx.shadowOffsetX = 2;
                ctx.shadowOffsetY = 2;
                ctx.shadowBlur = 2;
				ctx.beginPath();
				ctx.fillStyle = myBlack;
				ctx.lineWidth = parent.height * 0.05;
				ctx.moveTo(parent.width / 2, parent.height / 2);
				ctx.lineTo(parent.width / 2 + Math.cos((hour - 15) / 60 * 2 * pi) * width * 0.25, parent.height / 2 + Math.sin((hour - 15) / 60 * 2 * pi) * width * 0.25);
				ctx.stroke();
				ctx.closePath();
            }
        }

        Canvas {
            id: minuteHand
			visible: !displayAmbient
            property real minute: 0

            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();

                ctx.shadowColor = Qt.rgba(0, 0, 0, 0.5);
                ctx.shadowOffsetX = 1;
                ctx.shadowOffsetY = 1;
                ctx.shadowBlur = 2;
                ctx.beginPath();
                ctx.fillStyle = myBlack;
				ctx.lineWidth = parent.height * 0.03;
				ctx.moveTo(parent.width / 2, parent.height / 2);
                ctx.lineTo(parent.width / 2 + Math.cos((minute - 15) / 60 * 2 * pi) * width * 0.46, parent.height / 2 + Math.sin((minute - 15) / 60 * 2 * pi) * width * 0.46);
				ctx.stroke();
                ctx.closePath();
            }
        }

        Canvas {
			id: hourHandAmbient
			visible: displayAmbient
			property real hour: 0
			property real minute: 0

			anchors.fill: parent
			renderStrategy: Canvas.Cooperative
			onPaint: {
				var ctx = getContext("2d");
				ctx.reset();
				ctx.shadowColor = Qt.rgba(0, 0, 0, 0.5);
				ctx.shadowOffsetX = 2;
				ctx.shadowOffsetY = 2;
				ctx.shadowBlur = 2;
				ctx.beginPath();
				ctx.fillStyle = "white";
				ctx.strokeStyle = "white";
				ctx.lineWidth = parent.height * 0.05;
				ctx.moveTo(parent.width / 2, parent.height / 2);
				ctx.lineTo(parent.width / 2 + Math.cos((hour - 15) / 60 * 2 * pi) * width * 0.25, parent.height / 2 + Math.sin((hour - 15) / 60 * 2 * pi) * width * 0.25);
				ctx.stroke();
				ctx.closePath();
			}
		}

		Canvas {
			id: minuteHandAmbient

			property real minute: 0
			visible: displayAmbient
			anchors.fill: parent
			renderStrategy: Canvas.Cooperative
			onPaint: {
				var ctx = getContext("2d");
				ctx.reset();

				ctx.shadowColor = Qt.rgba(0, 0, 0, 0.5);
				ctx.shadowOffsetX = 1;
				ctx.shadowOffsetY = 1;
				ctx.shadowBlur = 2;
				ctx.beginPath();
				ctx.fillStyle = "white";
				ctx.strokeStyle = "white";
				ctx.lineWidth = parent.height * 0.03;
				ctx.moveTo(parent.width / 2, parent.height / 2);
				ctx.lineTo(parent.width / 2 + Math.cos((minute - 15) / 60 * 2 * pi) * width * 0.46, parent.height / 2 + Math.sin((minute - 15) / 60 * 2 * pi) * width * 0.46);
				ctx.stroke();
				ctx.closePath();
			}
		}

        Canvas {
            id: secondHand
			visible: !displayAmbient
            property real second: 0
            z: 3
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();

                ctx.lineWidth = parent.height * 0.01;
                ctx.beginPath();
                ctx.lineWidth = parent.height * 0.01;
                ctx.fillStyle = "red";

                ctx.fill();
                ctx.moveTo(parent.width / 2, parent.height / 2);
                ctx.strokeStyle = "red";
                ctx.lineTo(parent.width / 2 + Math.cos((15) / 60 * 2 * pi) * width * 0.23, parent.height / 2 + Math.sin((15) / 60 * 2 * pi) * width * 0.23);
                ctx.stroke();
                ctx.closePath();
                ctx.beginPath();
                ctx.fillStyle = "red";
                ctx.strokeStyle = "red";
                ctx.lineWidth = parent.height * 0.01;
                ctx.arc(parent.width / 2 + Math.cos((15) / 60 * 2 * pi) * width * 0.28, parent.height / 2 + Math.sin((15) / 60 * 2 * pi) * width * 0.28, parent.height * 0.05, 0, 2 * pi, false); // circle
                ctx.stroke();
                ctx.closePath();
                ctx.beginPath();
                ctx.lineWidth = parent.height * 0.01;
                ctx.moveTo(parent.width / 2 + Math.cos((15) / 60 * 2 * pi) * width * 0.33, parent.height / 2 + Math.sin((15) / 60 * 2 * pi) * width * 0.33); //second part of hand
                ctx.lineTo(parent.width / 2 + Math.cos((15) / 60 * 2 * pi) * width * 0.46, parent.height / 2 + Math.sin((15) / 60 * 2 * pi) * width * 0.46);
                ctx.stroke();
                ctx.closePath();
            }
            transform: Rotation {
                id: secondRot

                origin.x: width / 2
                origin.y: height / 2
            }
        }
        Canvas {
            id: middleBobbins
            z:4
            anchors.fill: parent
            renderStrategy: Canvas.Cooperative
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.lineWidth = parent.height * 0.01;
                ctx.fillStyle = myBlack;
                ctx.beginPath();
                    ctx.arc(parent.width / 2, parent.height / 2, parent.height * 0.04, 0, 6 * pi, false);
                    ctx.stroke();
                    ctx.fill();
                ctx.closePath();
            }
        }
        Image {
            id: logoRailway
            z: 2
            visible: !displayAmbient
            source: "../watchfaces-img/bundesbahn.svg"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: parent.height * -0.18
            width: parent.width / 7.7
            height: parent.height / 10
        }
        Image {
            id: logoRailwayInvert
            z: 2
            visible: displayAmbient
            source: "../watchfaces-img/bundesbahn-invert.svg"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: parent.height * -0.18
            width: parent.width / 7.7
            height: parent.height / 10
        }

        Timer {
            interval: 8
            repeat: true
            running: !displayAmbient && visible
            onTriggered: {
                var now = new Date();
                secondRot.angle = (now.getSeconds() * 1000 + now.getMilliseconds()) * 6 / 1000 + 6;
            }
        }

    }

    Connections {
        function onTimeChanged() {
            if (!visible)
                return ;

            var hour = wallClock.time.getHours();
            var minute = wallClock.time.getMinutes();
            var second = wallClock.time.getSeconds();



			if (secondHand.second !== second) {
				secondHand.second = second;
				secondHand.requestPaint();
			}
			if (minuteHand.minute !== minute) {
				minuteHand.minute = minute;
				hourHand.minute = minute;
				minuteHand.requestPaint();
				hourHand.hour = hour;
				hourHand.requestPaint();
			}
			if (minuteHandAmbient.minute !== minute) {
				minuteHandAmbient.minute = minute;
				hourHandAmbient.minute = minute;
				minuteHandAmbient.requestPaint();
				hourHandAmbient.hour = hour;
				hourHandAmbient.requestPaint();
			}
        }

        target: wallClock
    }

}
