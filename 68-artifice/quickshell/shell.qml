import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import "components"


ShellRoot {
    id: root
    property var activeNotifications: []
    property var allNotifications: []
    property int unreadCount: 0
    property bool dndEnabled: false

    NotificationServer {
        id: notifServer

        onNotification: notification => {
            console.log("Notification:", notification.summary, notification.body); // NOTE: remove later
            if (!dndEnabled) {
                activeNotifications = [notification];
                notificationPopup.visible = true;
                hideTimer.restart();
            }
            allNotifications.unshift(notification); // Add to history
            unreadCount++;
        }
    }

    Timer {
        id: hideTimer
        interval: 5000
        onTriggered: {
            activeNotifications = [];
            notificationPopup.visible = false
        }
    }

    // Create a bar for each monitor
    Variants {
        model: Quickshell.screens
        
        PanelWindow {
            property var modelData
            
            screen: modelData
            
            anchors {
                top: true
                left: true
                right: true
            }

            // NOTE: height is deprecated but not fatal
            height: 30
            
            Bar {
                notificationCount: unreadCount
                dndEnabled: root.dndEnabled
                onNotificationBellClicked: {
                    unreadCount = 0;
                }
                onDndToggled: {
                    root.dndEnabled = !root.dndEnabled;
                }
            }
        }
    }
    
    NotificationPopup {
      id: notificationPopup
      notifications: activeNotifications
    }

    Launcher {
        id: launcher
    }
}

