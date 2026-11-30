import QtQuick
import qs.theme as Theme

Rectangle {
    id: bell
    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    property int count: 0
    property bool dndEnabled: false
    signal clicked()
    signal dndToggled()

    Text {
        anchors.centerIn: parent
        text: bell.dndEnabled ? "󰂛" : "󰂚"
        color: bell.dndEnabled ? Theme.Theme.accent : Theme.Theme.text
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    Rectangle {
        visible: bell.count > 0 && !bell.dndEnabled
        anchors.right: parent.right
        anchors.top: parent.top
        width: Theme.Theme.badgeSize
        height: Theme.Theme.badgeSize
        radius: Theme.Theme.badgeSize / 2
        color: Theme.Theme.accent

        Text {
            anchors.centerIn: parent
            text: bell.count > 9 ? "9+" : bell.count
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
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                bell.dndToggled()
            } else {
                bell.clicked()
            }
        }
    }
}
