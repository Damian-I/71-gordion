import QtQuick
import Quickshell.Hyprland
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
    property var clipboardItems: []
    signal notificationBellClicked()
    signal dndToggled()
    signal toggleRead(int id)
    signal clearAll()
    signal copyNotifications(string text)
    signal copyClipboardItem(string text)
    signal deleteClipboardItem(string id)
    signal pinClipboardItem(string id)
    signal clearClipboardHistory()
    
    // Left side
    Row {
        anchors {
            left: parent.left
            leftMargin: theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: theme.spacingMedium
        
        Workspaces {}
        
        WindowTitle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 400) // Limit max width
        }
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
        
        StatusTray {
            onClicked: {
            }
        }
        
        UpdateIcon {
            onClicked: {
                // Future: trigger update check or open update manager
                console.log("Update icon clicked")
            }
        }
        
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
        clipboardItems: root.clipboardItems
        onCopyItem: text => root.copyClipboardItem(text)
        onDeleteItem: id => root.deleteClipboardItem(id)
        onPinItem: id => root.pinClipboardItem(id)
        onClearAll: root.clearClipboardHistory()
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
