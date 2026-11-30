import QtQuick
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: updateIcon
    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    property int updateCount: Services.UpdateService.updateList.length
    property bool hasUpdates: updateCount > 0

    signal clicked(var mouse)

    Text {
        anchors.centerIn: parent
        text: "󰚰"
        color: hasUpdates ? Theme.Theme.accent : Theme.Theme.text
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    Rectangle {
        visible: hasUpdates
        width: Theme.Theme.badgeSize
        height: Theme.Theme.badgeSize
        radius: height / 2
        color: Theme.Theme.error
        anchors.top: parent.top
        anchors.topMargin: Theme.Theme.badgeMargin
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.badgeMargin

        Text {
            anchors.centerIn: parent
            text: updateIcon.updateCount > 99 ? "99+" : updateIcon.updateCount
            color: Theme.Theme.primaryText
            font.pixelSize: Theme.Theme.badgeFontSize
            font.bold: true
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => updateIcon.clicked(mouse)
    }
}
