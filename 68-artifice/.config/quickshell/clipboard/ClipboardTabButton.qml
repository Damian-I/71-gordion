import QtQuick
import Quickshell
import qs.theme as Theme

Rectangle {
    id: tabButton
    width: 80
    height: Theme.Theme.inputHeight
    color: isActive ? Theme.Theme.primary : Theme.Theme.surface
    radius: Theme.Theme.inputRadius

    property string label: ""
    property bool isActive: false

    signal clicked()

    Text {
        anchors.centerIn: parent
        text: tabButton.label
        color: tabButton.isActive ? Theme.Theme.primaryText : Theme.Theme.text
        font.bold: true
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tabButton.clicked()
    }
}
