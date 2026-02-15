import QtQuick
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: bell
    width: theme.barItemWidth
    height: theme.barItemHeight
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    property int count: 0
    property bool dndEnabled: false
    signal clicked()
    signal dndToggled()
    
    Text {
        anchors.centerIn: parent
        text: bell.dndEnabled ? "󰂛" : "󰂚"
        color: bell.dndEnabled ? theme.accent : theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    Rectangle {
        visible: bell.count > 0 && !bell.dndEnabled
        anchors.right: parent.right
        anchors.top: parent.top
        width: theme.bellBadgeSize
        height: theme.bellBadgeSize
        radius: theme.bellBadgeSize / 2
        color: theme.accent
        
        Text {
            anchors.centerIn: parent
            text: bell.count > 9 ? "9+" : bell.count
            color: theme.primaryText
            font.pixelSize: theme.bellBadgeFontSize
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
