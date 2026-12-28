import QtQuick

Item {
    id: labeledSwitch

    // Mirrors org.asteroid.controls LabeledSwitch for watchface settings
    // pages: a text row whose checked state toggles on tap.
    property string text: ""
    property bool checked: false

    Label {
        anchors.centerIn: parent
        text: labeledSwitch.text + (labeledSwitch.checked ? " [on]" : " [off]")
    }

    MouseArea {
        anchors.fill: parent
        onClicked: labeledSwitch.checked = !labeledSwitch.checked
    }

}
