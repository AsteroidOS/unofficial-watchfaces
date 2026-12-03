/*
License for the digit images distributed with this watchface.

Copyright (c) 2003 by Bitstream, Inc. All Rights Reserved.
DejaVu changes are in public domain


Fonts are (c) Bitstream (see below). DejaVu changes are in public domain.

Bitstream Vera Fonts Copyright
------------------------------

Copyright (c) 2003 by Bitstream, Inc. All Rights Reserved. Bitstream Vera is a trademark of Bitstream, Inc.

Permission is hereby granted, free of charge, to any person obtaining a copy of the fonts accompanying this license ("Fonts") and associated documentation files (the "Font Software"), to reproduce and distribute the Font Software, including without limitation the rights to use, copy, merge, publish, distribute, and/or sell copies of the Font Software, and to permit persons to whom the Font Software is furnished to do so, subject to the following conditions:

The above copyright and trademark notices and this permission notice shall be included in all copies of one or more of the Font Software typefaces.

The Font Software may be modified, altered, or added to, and in particular the designs of glyphs or characters in the Fonts may be modified and additional glyphs or  or characters may be added to the Fonts, only if the fonts are renamed to names not containing either the words "Bitstream" or the word "Vera".

This License becomes null and void to the extent applicable to Fonts or Font Software that has been modified and is distributed under the "Bitstream Vera" names.

The Font Software may be sold as part of a larger software package but no copy of one or more of the Font Software typefaces may be sold by itself.

THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL BITSTREAM OR THE GNOME FOUNDATION BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM OTHER DEALINGS IN THE FONT SOFTWARE.

Except as contained in this notice, the names of Gnome, the Gnome Foundation, and Bitstream Inc., shall not be used in advertising or otherwise to promote the sale, use or other dealings in this Font Software without prior written authorization from the Gnome Foundation or Bitstream Inc., respectively. For further information, contact: fonts at gnome dot org.
*/

import QtQuick 2.15

Item {
    id: face
    anchors.fill: parent

    readonly property real side: Math.min(width, height)
    readonly property bool ambient: displayAmbient
    readonly property date now: wallClock.time
    readonly property string hours: use12H.value
        ? String(now.getHours() % 12 || 12)
        : ("0" + now.getHours()).slice(-2)
    readonly property string timeText: hours + ":" + ("0" + now.getMinutes()).slice(-2)

    Rectangle {
        anchors.fill: parent
        color: face.ambient ? "#000000" : "#f7efdc"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height / 2 - face.side * 0.26
        visible: !face.ambient
        text: "P A P I E R"
        color: "#292824"
        font.pixelSize: face.side * 0.038
        font.bold: true
    }

    Row {
        anchors.centerIn: parent
        spacing: face.side * 0.006
        Repeater {
            model: face.timeText.split("")
            Image {
                height: face.side * (face.ambient ? 0.155 : 0.20)
                width: height * (modelData === ":" ? 0.42 : 0.78)
                fillMode: Image.Stretch
                smooth: true
                source: "../watchfaces-img/norulab-papier-" + (face.ambient ? "veille-" : "encre-")
                        + (modelData === ":" ? "colon" : modelData) + ".png"
            }
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height / 2 + face.side * (face.ambient ? 0.118 : 0.14)
        width: face.side * (face.ambient ? 0.31 : 0.55)
        height: Math.max(1, Math.round(face.side / 155))
        color: face.ambient ? "#9a7470" : "#a33b37"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height / 2 + face.side * 0.165
        visible: !face.ambient
        text: Qt.formatDate(face.now, "ddd d MMM")
              + (use12H.value ? (face.now.getHours() < 12 ? " · AM" : " · PM") : "")
        font.pixelSize: face.side * 0.048
        color: "#292824"
    }
}
