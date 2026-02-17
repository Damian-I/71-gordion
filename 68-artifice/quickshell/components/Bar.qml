import QtQuick
import Quickshell.Hyprland
import ".." as Root
import "widgets"
import "audio"
import "network"
import "notifications"
import "updates"
import "clipboard"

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
    signal toggleRead(var id)
    signal deleteNotification(var id)
    signal clearAll()
    signal copyNotifications(string text)
    signal copyClipboardItem(string text)
    signal deleteClipboardItem(string id)
    signal pinClipboardItem(string id)
    signal clearClipboardHistory()
    signal toggleDashboard()
    
    function closePopups(except) {
        if (except !== notificationCenterLoader && notificationCenterLoader.active) notificationCenterLoader.item.visible = false
        if (except !== clipboardManagerLoader && clipboardManagerLoader.active) clipboardManagerLoader.item.visible = false
        if (except !== updateManagerLoader && updateManagerLoader.active) updateManagerLoader.item.visible = false
        if (except !== audioControlCenterLoader && audioControlCenterLoader.active) audioControlCenterLoader.item.visible = false
        if (except !== networkPanelLoader && networkPanelLoader.active) networkPanelLoader.item.visible = false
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
            onClicked: (mouse) => root.toggleDashboard()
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

        NetworkIcon {
            id: networkIcon
            onClicked: {
                if (!networkPanelLoader.active) {
                    networkPanelLoader.active = true;
                } else {
                    if (!networkPanelLoader.item.visible) closePopups(networkPanelLoader)
                    networkPanelLoader.item.visible = !networkPanelLoader.item.visible
                }
            }
        }
        
        VolumeIcon {
            id: volumeIcon
            activeScreen: root.activeScreen
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    if (!audioControlCenterLoader.active) {
                        audioControlCenterLoader.active = true;
                    } else {
                        if (!audioControlCenterLoader.item.visible) closePopups(audioControlCenterLoader)
                        audioControlCenterLoader.item.visible = !audioControlCenterLoader.item.visible
                    }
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
                    if (!updateManagerLoader.active) {
                         updateManagerLoader.active = true;
                    } else {
                        if (!updateManagerLoader.item.visible) closePopups(updateManagerLoader)
                        updateManagerLoader.item.visible = !updateManagerLoader.item.visible
                    }
                }
            }
        }
        
        ClipboardIcon {
            onClicked: {
                if (!clipboardManagerLoader.active) {
                    clipboardManagerLoader.active = true;
                } else {
                    if (!clipboardManagerLoader.item.visible) closePopups(clipboardManagerLoader)
                    clipboardManagerLoader.item.visible = !clipboardManagerLoader.item.visible
                }
            }
        }
        
        NotificationBell {
            count: notificationCount
            dndEnabled: root.dndEnabled
            onClicked: {
                if (!notificationCenterLoader.active) {
                     notificationCenterLoader.active = true;
                } else {
                    if (!notificationCenterLoader.item.visible) closePopups(notificationCenterLoader)
                    notificationCenterLoader.item.visible = !notificationCenterLoader.item.visible
                }
                notificationBellClicked()
            }
            onDndToggled: root.dndToggled()
        } 
    }
    
    
    // Clipboard Manager Loader
    Loader {
        id: clipboardManagerLoader
        active: false
        source: "clipboard/ClipboardManager.qml"
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.clipboardItems = Qt.binding(() => root.clipboardItems)
            item.copyItem.connect(text => root.copyClipboardItem(text))
            item.deleteItem.connect(id => root.deleteClipboardItem(id))
            item.pinItem.connect(id => root.pinClipboardItem(id))
            item.clearAll.connect(() => root.clearClipboardHistory())
            
            closePopups(clipboardManagerLoader)
            item.visible = true
        }
    }
    
    // Notification Center Loader
    Loader {
        id: notificationCenterLoader
        active: false
        source: "notifications/NotificationCenter.qml"
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.notifications = Qt.binding(() => root.notifications)
            item.toggleRead.connect(id => root.toggleRead(id))
            item.deleteNotification.connect(id => root.deleteNotification(id))
            item.clearAll.connect(() => root.clearAll())
            item.copyNotifications.connect(text => root.copyNotifications(text))
            
            closePopups(notificationCenterLoader)
            item.visible = true
        }
    }
    
    // Update Manager Loader
    Loader {
        id: updateManagerLoader
        active: false
        source: "updates/UpdateManager.qml"
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.updates = Qt.binding(() => updateIcon ? updateIcon.updateList : [])
            item.lastCheckTime = Qt.binding(() => updateIcon ? updateIcon.lastCheckTime : new Date())
            item.updateFinished.connect(() => { if(updateIcon) updateIcon.refresh() })
            
            closePopups(updateManagerLoader)
            item.visible = true
        }
    }
    
    // Audio Control Center Loader
    Loader {
        id: audioControlCenterLoader
        active: false
        source: "audio/AudioControlCenter.qml"
        onLoaded: {
             item.screen = Qt.binding(() => root.activeScreen)
             
             closePopups(audioControlCenterLoader)
             item.visible = true
        }
    }

    // Network Panel Loader
    Loader {
        id: networkPanelLoader
        active: false
        source: "network/NetworkPanel.qml"
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.vpnConnected = Qt.binding(() => networkIcon.vpnConnected)
            
            
            closePopups(networkPanelLoader)
            item.visible = true
        }
    }

}
