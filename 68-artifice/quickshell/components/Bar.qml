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
    property var activeScreen
    signal notificationBellClicked()
    signal dndToggled()
    signal toggleRead(int id)
    signal clearAll()
    signal copyNotifications(string text)
    signal copyClipboardItem(string text)
    signal deleteClipboardItem(string id)
    signal pinClipboardItem(string id)
    signal clearClipboardHistory()
    signal openWallpaperPicker()
    
    function closePopups(except) {
        if (except !== notificationCenter) notificationCenter.visible = false
        if (except !== clipboardManager) clipboardManager.visible = false
        if (except !== updateManager) updateManager.visible = false
        if (except !== calendarPopup) calendarPopup.visible = false
        if (except !== audioControlCenter) audioControlCenter.visible = false
    }

    // Dismiss popups on bar click (background)
    MouseArea {
        anchors.fill: parent
        onClicked: closePopups(null)
        z: -1
    }
    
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
            width: Math.min(implicitWidth, theme.windowTitleMaxWidth) // Limit max width
        }
    }
    
    // Center
    Row {
        anchors.centerIn: parent
        spacing: theme.spacingMedium
        
        DateTime {
            id: dateTime
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    openWallpaperPicker()
                } else {
                    if (!calendarPopup.visible) closePopups(calendarPopup)
                    calendarPopup.visible = !calendarPopup.visible
                }
            }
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
        
        VolumeIcon {
            id: volumeIcon
            activeScreen: root.activeScreen
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    if (!audioControlCenter.visible) closePopups(audioControlCenter)
                    audioControlCenter.visible = !audioControlCenter.visible
                } else {
                    volumeIcon.toggleMute()
                }
            }
        }
        
        UpdateIcon {
            id: updateIcon
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    updateIcon.refresh()
                } else {
                    if (!updateManager.visible) closePopups(updateManager)
                    updateManager.visible = !updateManager.visible
                }
            }
        }
        
        ClipboardIcon {
            onClicked: {
                if (!clipboardManager.visible) closePopups(clipboardManager)
                clipboardManager.visible = !clipboardManager.visible
            }
        }
        
        NotificationBell {
            count: notificationCount
            dndEnabled: root.dndEnabled
            onClicked: {
                if (!notificationCenter.visible) closePopups(notificationCenter)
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
    
    // Update Manager
    UpdateManager {
        id: updateManager
        updates: updateIcon ? updateIcon.updateList : []
        onUpdateFinished: {
            if(updateIcon) updateIcon.refresh()
        }
    }
    
    // Audio Control Center
    AudioControlCenter {
        id: audioControlCenter
        screen: root.activeScreen
    }

}
