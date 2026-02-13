import QtQuick
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: bell
    width: 30
    height: 24
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    property int count: 0
    signal clicked()
    
    Text {
        anchors.centerIn: parent
        text: "󰂚"
        color: theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    Rectangle {
        visible: bell.count > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 2
        
        width: 16
        height: 16
        radius: 8
        color: theme.accent
        
        Text {
            anchors.centerIn: parent
            text: bell.count > 9 ? "9+" : bell.count
            color: theme.primaryText
            font.pixelSize: 8
            font.bold: true
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: bell.clicked()
    }
}
