//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Io
import "components"
import "components/wallpaper"
import "components/notifications"
import "components/launcher"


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
    
    // Shuffle Properties
    property bool shuffleEnabled: false
    property int shuffleInterval: 15
    property var wallpapers: []
    
    // Initialize
    Component.onCompleted: {
        loadConfigProcess.running = true;
        loadWallpapersProcess.running = true;
        
        // Initial load of current wallpaper if not set by config? 
        // Actually wallpaperInitProcess handles 'get' which might return current
        wallpaperInitProcess.running = true
        
        loadProcess.running = true;
        clipboardLoadProcess.running = true;
        
        // Load theme
        loadThemeProcess.running = true;
    }

    Process {
        id: wallpaperInitProcess
        command: ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "get"]
        stdout: SplitParser {
            onRead: data => {
                var path = data.trim();
                if (path) root.currentWallpaper = path;
            }
        }
    }
    
    Process {
        id: loadConfigProcess
        command: ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--get"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var config = JSON.parse(data);
                    root.shuffleEnabled = config.shuffle;
                    root.shuffleInterval = config.shuffle_interval;
                } catch(e) {
                    console.log("Error parsing wallpaper config:", e);
                }
            }
        }
    }
    
    Process {
        id: loadWallpapersProcess
        command: ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "list"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    root.wallpapers = JSON.parse(data);
                } catch(e) {
                    console.log("Error parsing wallpaper list:", e);
                }
            }
        }
    }
    
    Process {
        id: setWallpaperProcess
        onExited: exitCode => {
            if (exitCode === 0) {
                 loadThemeProcess.running = true;
            }
        }
    }
    
    Process {
        id: saveConfigProcess
    }
    
    Process {
        id: loadThemeProcess
        command: ["cat", Qt.resolvedUrl("theme_colors.json").toString().replace("file://", "")]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var colors = JSON.parse(data);
                    theme.loadTheme(colors);
                    console.log("Theme loaded successfully");
                } catch(e) {
                    console.log("Error parsing theme colors:", e);
                }
            }
        }
    }
    
    Timer {
        id: shuffleTimer
        interval: root.shuffleInterval * 60 * 1000 // minutes to ms
        running: root.shuffleEnabled
        repeat: true
        triggeredOnStart: false // Don't change immediately on load
        onTriggered: {
            if (root.wallpapers.length > 0) {
                var randomIndex = Math.floor(Math.random() * root.wallpapers.length);
                var randomWallpaper = root.wallpapers[randomIndex];
                
                setWallpaperProcess.command = ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "set", randomWallpaper];
                setWallpaperProcess.running = true;
                root.currentWallpaper = randomWallpaper;
                console.log("Shuffle: Set random wallpaper: " + randomWallpaper);
            } else {
                // Retry loading wallpapers if empty
                loadWallpapersProcess.running = true;
            }
        }
    }
    
    function setShuffle(enabled) {
        if (enabled !== root.shuffleEnabled) {
            root.shuffleEnabled = enabled;
            saveConfigProcess.command = ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--set-shuffle", enabled ? "true" : "false"];
            saveConfigProcess.running = true;
        }
    }
    
    function setShuffleInterval(interval) {
        if (interval !== root.shuffleInterval) {
            root.shuffleInterval = interval;
            saveConfigProcess.command = ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--set-interval", String(interval)];
            saveConfigProcess.running = true;
        }
    }
    
    function setWallpaper(path) {
        setWallpaperProcess.command = ["python3", Qt.resolvedUrl("scripts/wallpaper_manager.py").toString().replace("file://", ""), "set", path];
        setWallpaperProcess.running = true;
        root.currentWallpaper = path;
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
        source: "components/dashboard/Dashboard.qml"
        
        onStatusChanged: {
            if (status == Loader.Error) {
                console.log("DashboardLoader Error:", sourceComponent ? sourceComponent.errorString() : "Unknown error");
            }
        }

        onLoaded: {
            if (!item) return;

            // Bind properties
            item.shuffleEnabled = Qt.binding(function() { return root.shuffleEnabled });
            item.shuffleInterval = Qt.binding(function() { return root.shuffleInterval });
            item.wallpapers = Qt.binding(function() { return root.wallpapers });
            
            // Connect signals
            item.requestSetShuffle.connect(root.setShuffle);
            item.requestSetInterval.connect(root.setShuffleInterval);
            item.requestSetWallpaper.connect(root.setWallpaper);
            item.requestRefreshWallpapers.connect(() => {
                console.log("Refreshing wallpapers from Dashboard request");
                loadWallpapersProcess.running = false; // Force restart if running
                loadWallpapersProcess.running = true;
            });
            
            // Old signal support if needed
            item.wallpaperSelected.connect(path => root.currentWallpaper = path);
            
            item.visible = true;
        }
    }

    function toggleDashboard() {
        if (!dashboardLoader.active) {
            dashboardLoader.active = true;
        } else {
            if (dashboardLoader.status == Loader.Ready && dashboardLoader.item) {
                dashboardLoader.item.visible = !dashboardLoader.item.visible;
            } else if (dashboardLoader.status == Loader.Error) {
                console.log("Dashboard failed to load previously. Retrying...");
                dashboardLoader.active = false;
                dashboardLoader.active = true;
            } else {
                 console.log("Dashboard is causing issues. Resetting.");
                 dashboardLoader.active = false;
                 dashboardLoader.active = true;
            }
        }
    }

    Launcher {
        id: launcher
    }
}