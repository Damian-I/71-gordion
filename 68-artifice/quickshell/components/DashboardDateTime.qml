import QtQuick
import QtQuick.Layouts
import ".." as Root

Rectangle {
    id: root
    Root.Theme { id: theme }

    width: theme.calendarWidth + theme.spacingLarge * 2
    height: clockColumn.height + theme.spacingLarge * 2
    color: theme.surface
    radius: theme.radiusLarge
    border.color: theme.border
    border.width: theme.borderWidth
    
    Column {
        id: clockColumn
        anchors.centerIn: parent
        spacing: theme.spacingSmall
        
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: theme.text
            font.pixelSize: theme.fontSizeClock
            font.bold: true
        }
        
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: theme.textSecondary
            font.pixelSize: theme.fontSizeDate
        }
    }
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        // Force update by assigning text? Qt.formatTime updates if Date() is new
        // Actually, just calling Qt.formatTime(new Date()) in binding will update if something triggers re-eval.
        // A simple way is a property that updates every second
        property var tick: 0
        onTriggered: tick++
    }
}
