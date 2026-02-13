import QtQuick
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    anchors.fill: parent
    color: theme.background
    property int notificationCount: 0
    signal notificationBellClicked()
    
    // Left side
    Row {
        anchors {
            left: parent.left
            leftMargin: theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: theme.spacingMedium
        
        Workspaces {}
    }
    
    // Center
    Row {
        anchors.centerIn: parent
        spacing: theme.spacingMedium
        
        DateTime {
            id: dateTime
            onClicked: calendarPopup.visible = !calendarPopup.visible
        }
    }
    
    // Right side (for future widgets)
    Row {
        anchors {
            right: parent.right
            rightMargin: theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: theme.spacingMedium
        
        NotificationBell {
            count: notificationCount
            onClicked: notificationBellClicked()
        } 
        // Add widgets here later
    }
    
    // Calendar popup
    CalendarPopup {
        id: calendarPopup
    }
}
