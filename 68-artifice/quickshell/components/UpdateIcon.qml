import QtQuick
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: updateIcon
    width: theme.barHeight
    height: theme.barHeight * 0.8
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    signal clicked()
    
    // Todo: Logic to check for updates
    property int updateCount: 0
    property bool hasUpdates: updateCount > 0
    
    Text {
        anchors.centerIn: parent
        text: "󰚰" // Package icon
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
            updateIcon.clicked()
        }
    }
}
