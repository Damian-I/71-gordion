import QtQuick
import ".." as Root

Rectangle {
    id: root
    Root.Theme { id: theme }
    
    height: theme.barHeight
    width: parent.width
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
    
    // Right side
    Row {
        anchors {
            right: parent.right
            rightMargin: theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: theme.spacingMedium
        
        ClipboardIcon {
            onClicked: {
                clipboardManager.visible = !clipboardManager.visible
            }
        }
        
        NotificationBell {
            count: notificationCount
            dndEnabled: root.dndEnabled
            onClicked: {
                notificationCenter.visible = !notificationCenter.visible
                notificationBellClicked()
            }
            onDndToggled: root.dndToggled()
        } 
    }
    
    // Calendar popup
    CalendarPopup {
        id: calendarPopup
    }
    
    // Clipboard Manager
    ClipboardManager {
        id: clipboardManager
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
