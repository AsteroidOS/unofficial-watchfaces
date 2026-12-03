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
