import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Io
import "components"


ShellRoot {
    id: root
    property var activeNotifications: []
    property var allNotifications: []
    property int unreadCount: 0
    property bool dndEnabled: false

    property string scriptPath: "/home/zemmy/.config/quickshell/scripts/notification_manager.py"

    Process {
        id: loadProcess
        command: ["python3", scriptPath, "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    // Ensure valid array
                    if (Array.isArray(loaded)) {
                        root.allNotifications = loaded;
                        // Count unread? Maybe just reset or count all as read on startup.
                        // Let's assume on startup unread is 0 unless we persist that too.
                        // For now, history is restored but treated as "read" or just history.
                    }
                } catch (e) {
                    console.log("Failed to parse notifications:", e);
                }
            }
        }
    }

    Process {
        id: saveProcess
        // command set dynamically
    }

    Component.onCompleted: {
        loadProcess.running = true;
    }

    NotificationServer {
        id: notifServer

        onNotification: notification => {
            console.log("Notification:", notification.summary, notification.body); // NOTE: remove later
            if (!root.dndEnabled) {
                activeNotifications = [notification];
                notificationPopup.visible = true;
                hideTimer.restart();
            }
            
            // Create a persistent plain object copy
            var notifData = {
                summary: notification.summary,
                body: notification.body,
                appName: notification.appName,
                id: notification.id, // helpful for deduping/removal later
                timestamp: new Date().getTime()
            };
            
            var newHistory = [notifData];
            // Limit history to e.g., 50 to prevent infinite growth
            var limit = 50;
            for (var i = 0; i < root.allNotifications.length && i < limit; i++) {
                newHistory.push(root.allNotifications[i]);
            }
            root.allNotifications = newHistory; // Trigger binding update
            unreadCount++;
            
            // Persist
             saveProcess.command = ["python3", scriptPath, "save", 
                "--id", String(notifData.id),
                "--app-name", notifData.appName || "",
                "--summary", notifData.summary || "",
                "--body", notifData.body || "",
                "--image-path", notification.imagePath || "" // pass image path if available
            ];
            saveProcess.running = true;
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
                notifications: root.allNotifications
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

