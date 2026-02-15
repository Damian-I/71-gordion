import QtQuick
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: statusTray
    width: theme.barHeight
    height: theme.barHeight * 0.8
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    property bool expanded: false
    signal clicked()
    
    Text {
        anchors.centerIn: parent
        text: statusTray.expanded ? "󰅁" : "󰅀"
        color: theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: {
            statusTray.expanded = !statusTray.expanded
            statusTray.clicked()
        }
    }
}
