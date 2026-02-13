import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Io
import "components"


ShellRoot {
    id: root
    Theme { id: theme }
    property var activeNotifications: []
    property var allNotifications: []
    property int unreadCount: 0
    property bool dndEnabled: false

    property string scriptPath: "/home/zemmy/.config/quickshell/scripts/notification_manager.py"

    function toggleRead(id) {
        var list = root.allNotifications;
        var newList = [];
        var changed = false;
        
        for (var i = 0; i < list.length; i++) {
            var item = list[i];
            if (item.id === id) {
                // Toggle read status
                // Create copy to ensure reactivity if needed, though replacing array does it
                var newItem = Object.assign({}, item);
                newItem.read = !newItem.read;
                newList.push(newItem);
                changed = true;
            } else {
                newList.push(item);
            }
        }
        
        if (changed) {
            root.allNotifications = newList;
            saveDump();
        }
    }
    
    function clearAll() {
        root.allNotifications = [];
        root.unreadCount = 0;
        saveDump();
    }
    
    function copyNotifications(text) {
        saveProcess.command = ["python3", scriptPath, "copy", "--text", text];
        saveProcess.running = true;
    }
    
    function saveDump() {
        saveProcess.command = ["python3", scriptPath, "dump", "--data", JSON.stringify(root.allNotifications)];
        saveProcess.running = true;
    }

    Process {
        id: loadProcess
        command: ["python3", scriptPath, "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    if (Array.isArray(loaded)) {
                        root.allNotifications = loaded;
                        
                        // Recalculate unread count
                        var unread = 0;
                        for (var i = 0; i < loaded.length; i++) {
                            if (!loaded[i].read) unread++;
                        }
                        root.unreadCount = unread;
                    }
                } catch (e) {
                    console.log("Failed to parse notifications:", e);
                }
            }
        }
    }

    Process {
        id: saveProcess
    }

    Component.onCompleted: {
        loadProcess.running = true;
    }

    NotificationServer {
        id: notifServer

        onNotification: notification => {
            console.log("Notification:", notification.summary, notification.body); 
            if (!root.dndEnabled) {
                activeNotifications = [notification];
                notificationPopup.visible = true;
                hideTimer.restart();
            }
            
            var notifData = {
                summary: notification.summary,
                body: notification.body,
                appName: notification.appName,
                id: notification.id,
                timestamp: new Date().getTime(),
                read: false
            };
            
            var newHistory = [notifData];
            var limit = theme.notifLimit;
            for (var i = 0; i < root.allNotifications.length && i < limit; i++) {
                newHistory.push(root.allNotifications[i]);
            }
            root.allNotifications = newHistory;
            unreadCount++;
            
            // Save single (still efficient for append)
            saveProcess.command = ["python3", scriptPath, "save", 
                "--id", String(notifData.id),
                "--app-name", notifData.appName || "",
                "--summary", notifData.summary || "",
                "--body", notifData.body || "",
                "--image-path", notification.imagePath || ""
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

            WlrLayershell.exclusiveZone: theme.barHeight
            height: theme.barHeight
            color: "transparent"
            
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
                onToggleRead: id => root.toggleRead(id)
                onClearAll: root.clearAll()
                onCopyNotifications: text => root.copyNotifications(text)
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

