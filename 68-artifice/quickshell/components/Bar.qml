import QtQuick
import ".." as Root

Rectangle {
    id: root
    Root.Theme { id: theme }
    
    anchors.fill: parent
    color: theme.background
    property int notificationCount: 0
    property bool dndEnabled: false
    property var notifications: []
    signal notificationBellClicked()
    signal dndToggled()
    signal toggleRead(int id)
    signal clearAll()
    signal copyNotifications(string text)
    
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
            dndEnabled: root.dndEnabled
            onClicked: {
                // Toggle notification center
                notificationCenter.visible = !notificationCenter.visible
                notificationBellClicked()
            }
            onDndToggled: root.dndToggled()
        } 
        // Add widgets here later
    }
    
    // Calendar popup
    CalendarPopup {
        id: calendarPopup
    }
    
    // Notification Center
    NotificationCenter {
        id: notificationCenter
        notifications: root.notifications
        onToggleRead: (id) => root.toggleRead(id)
        onClearAll: root.clearAll()
        onCopyNotifications: text => root.copyNotifications(text)
    }
}
