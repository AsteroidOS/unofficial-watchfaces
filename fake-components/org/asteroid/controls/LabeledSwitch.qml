import QtQuick

Item {
    id: control

    property string text
    property bool checked: false

    Label {
        anchors.centerIn: parent
        text: control.text + (control.checked ? " ✓" : " ○")
    }

    MouseArea {
        anchors.fill: parent
        onClicked: control.checked = !control.checked
    }

}
