import QtQuick
import qs.theme as Theme

Rectangle {
    id: clipboardIcon
    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    signal clicked()

    Text {
        anchors.centerIn: parent
        text: "󰅇"
        color: Theme.Theme.text
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: clipboardIcon.clicked()
    }
}
