//@ pragma UseQApplication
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
    ListModel { id: activeNotifications }
    property var allNotifications: []
    property int unreadCount: 0
    property bool dndEnabled: false
    property var clipboardHistory: []

    property string scriptPath: Qt.resolvedUrl("scripts/notification_manager.py").toString().replace("file://", "")
    property string clipboardScriptPath: Qt.resolvedUrl("scripts/clipboard_service.py").toString().replace("file://", "")
    property string currentWallpaper: ""

    Process {
        id: wallpaperInitProcess
        command: ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "get"]
        stdout: SplitParser {
            onRead: data => {
                var path = data.trim();
                if (path) root.currentWallpaper = path;
            }
        }
        Component.onCompleted: running = true
    }

    function toggleRead(id) {
        var list = root.allNotifications;
        var newList = [];
        var changed = false;
        
        for (var i = 0; i < list.length; i++) {
            var item = list[i];
            if (item.id == id) {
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
            // Optimised save: just toggle read on backend
            saveProcess.command = ["python3", scriptPath, "mark_read", "--id", String(id)];
            saveProcess.running = true;
        }
    }
    
    
    function deleteNotification(id) {
        var list = root.allNotifications;
        var newList = [];
        var changed = false;
        
        for (var i = 0; i < list.length; i++) {
            if (list[i].id != id) {
                newList.push(list[i]);
            } else {
                changed = true;
            }
        }
        
        if (changed) {
            root.allNotifications = newList;
            
            // Recalculate unread count
            var unread = 0;
            for (var i = 0; i < newList.length; i++) {
                if (!newList[i].read) unread++;
            }
            root.unreadCount = unread;
            
            // Optimised save: just delete on backend
            saveProcess.command = ["python3", scriptPath, "delete", "--id", String(id)];
            saveProcess.running = true;
        }
    }
    
    function clearAll() {
        root.allNotifications = [];
        root.unreadCount = 0;
        saveProcess.command = ["python3", scriptPath, "clear"];
        saveProcess.running = true;
    }
    
    function copyNotifications(text) {
        saveProcess.command = ["python3", scriptPath, "copy", "--text", text];
        saveProcess.running = true;
    }
    

    
    // Clipboard functions
    function copyClipboardItem(id) {
        // Stop any existing copy process (this triggers onRunningChanged -> restart timer)
        clipboardCopyProcess.running = false;
        
        clipboardCopyProcess.command = ["python3", clipboardScriptPath, "copy", "--id", String(id)];
        clipboardCopyProcess.running = true;
    }
    
    function deleteClipboardItem(id) {
        clipboardManageProcess.command = ["python3", clipboardScriptPath, "delete", "--id", String(id)];
        clipboardManageProcess.running = true;
    }
    
    function clearClipboardHistory() {
        clipboardManageProcess.command = ["python3", clipboardScriptPath, "clear"];
        clipboardManageProcess.running = true;
    }

    function pinClipboardItem(id) {
        clipboardManageProcess.command = ["python3", clipboardScriptPath, "pin", "--id", String(id)];
        clipboardManageProcess.running = true;
    }

    function dismissActiveNotification(id) {
        for (var i = 0; i < activeNotifications.count; i++) {
            if (activeNotifications.get(i).notifId === id) {
                activeNotifications.remove(i);
                break;
            }
        }
        if (activeNotifications.count === 0) {
            notificationPopup.visible = false;
        }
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
    
    // Clipboard processes
    Process {
        id: clipboardLoadProcess
        command: ["python3", clipboardScriptPath, "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    if (Array.isArray(loaded)) {
                        root.clipboardHistory = loaded;
                        console.log("Loaded", loaded.length, "clipboard items");
                        if (loaded.length > 0) {
                            console.log("First item:", JSON.stringify(loaded[0]));
                        }
                    }
                } catch (e) {
                    console.log("Failed to parse clipboard history:", e);
                }
            }
        }
    }
    
    Process {
        id: clipboardSaveProcess
    }
    
    Process {
        id: clipboardCopyProcess
        stdout: SplitParser { onRead: data => console.log("Clipboard Copy Stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("Clipboard Copy Error:", data) }
        
        onRunningChanged: {
            if (running) {
                // Determine we are holding the clipboard
                clipboardWatcherDelayTimer.stop();
                clipboardWatchProcess.running = false;
                console.log("Clipboard Copy started - Pausing watcher");
            } else {
                // We lost clipboard ownership
                console.log("Clipboard Copy finished - Restarting watcher in 500ms");
                clipboardWatcherDelayTimer.restart();
            }
        }
    }
    
    // Process for management actions (delete, clear, pin) that SHOULD trigger a reload
    Process {
        id: clipboardManageProcess
        onExited: {
            console.log("Clipboard management action finished, reloading...");
            clipboardLoadProcess.running = true;
        }
        stdout: SplitParser { onRead: data => console.log("Clipboard Manage Stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("Clipboard Manage Error:", data) }
    }
    
    // Timer to delay watcher restart after copy process exits
    Timer {
        id: clipboardWatcherDelayTimer
        interval: 500
        repeat: false
        onTriggered: {
            console.log("Restarting clipboard watcher...");
            clipboardWatchProcess.running = true;
        }
    }

    Process {
        id: clipboardWatchProcess
        command: ["wl-paste", "--watch", "python3", clipboardScriptPath, "handle-change"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                console.log("Clipboard update:", data);
                // Reload history when service confirms a save
                clipboardLoadProcess.running = true;
            }
        }
        stderr: SplitParser {
            onRead: data => {
                console.log("Clipboard service error:", data);
            }
        }
    }

    Component.onCompleted: {
        loadProcess.running = true;
        clipboardLoadProcess.running = true;
    }

    NotificationServer {
        id: notifServer

        onNotification: notification => {
            console.log("Notification:", notification.summary, notification.body); 
            
            var dataCopy = {
                summary: notification.summary || "",
                body: notification.body || "",
                appName: notification.appName || "",
                notifId: notification.id,
                imagePath: notification.imagePath || ""
            };

            if (!root.dndEnabled) {
                activeNotifications.append(dataCopy);
                notificationPopup.visible = true;
            }
            
            var notifData = {
                summary: dataCopy.summary,
                body: dataCopy.body,
                appName: dataCopy.appName,
                id: dataCopy.notifId,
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
            WlrLayershell.layer: WlrLayer.Top
            implicitHeight: theme.barHeight
            color: "transparent"
            
            Bar {
                activeScreen: modelData
                notificationCount: unreadCount
                dndEnabled: root.dndEnabled
                notifications: root.allNotifications
                clipboardItems: root.clipboardHistory
                onNotificationBellClicked: {
                    unreadCount = 0;
                }
                onDndToggled: {
                    root.dndEnabled = !root.dndEnabled;
                }
                onToggleRead: id => root.toggleRead(id)
                onDeleteNotification: id => root.deleteNotification(id)
                onClearAll: root.clearAll()
                onCopyNotifications: text => root.copyNotifications(text)
                onCopyClipboardItem: id => root.copyClipboardItem(id)
                onDeleteClipboardItem: id => root.deleteClipboardItem(id)
                onPinClipboardItem: id => root.pinClipboardItem(id)
                onClearClipboardHistory: root.clearClipboardHistory()
                onToggleDashboard: root.toggleDashboard()
            }
        }
    }
    
    // Create wallpaper window for each monitor
    Variants {
        model: Quickshell.screens
        
        WallpaperWindow {
            property var modelData
            screen: modelData
            wallpaperPath: root.currentWallpaper
        }
    }
    
    NotificationPopup {
        id: notificationPopup
        notifications: activeNotifications
        onDismiss: id => root.dismissActiveNotification(id)
    }

    Loader {
        id: dashboardLoader
        active: false
        source: "components/DashboardPopup.qml"
        onLoaded: {
            item.wallpaperSelected.connect(path => root.currentWallpaper = path);
            item.visible = true;
        }
    }

    function toggleDashboard() {
        if (!dashboardLoader.active) {
            dashboardLoader.active = true;
        } else {
            dashboardLoader.item.visible = !dashboardLoader.item.visible;
        }
    }

    Launcher {
        id: launcher
    }
}