import QtQuick
import Quickshell
import "../../" as Root

Rectangle {
    Root.Theme { id: theme }

    id: tabButton
    width: 80
    height: theme.inputHeight
    color: isActive ? theme.primary : theme.surface
    radius: theme.inputRadius

    property string label: ""
    property bool isActive: false

    signal clicked()

    Text {
        anchors.centerIn: parent
        text: tabButton.label
        color: tabButton.isActive ? theme.primaryText : theme.text
        font.bold: true
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tabButton.clicked()
    }
}
