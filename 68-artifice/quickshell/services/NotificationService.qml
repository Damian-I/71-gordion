import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property var allNotifications: []
    property int unreadCount: 0
    property bool dndEnabled: false

    // ──── Active (popup) notifications model ────
    property ListModel activeNotifications: ListModel {}

    // Store actual notification objects to invoke actions
    property var notificationObjectMap: ({})

    // ──── Notification Server ────
    NotificationServer {
        id: notifServer

        onNotification: notification => {
            console.log("[NotificationService] Received:", notification.summary, notification.body);

            var dataCopy = {
                summary: notification.summary || "",
                body: notification.body || "",
                appName: notification.appName || "",
                notifId: notification.id,
                imagePath: notification.imagePath || ""
            };

            // Show popup if DnD is off
            if (!service.dndEnabled) {
                console.log("[NotificationService] Storing notif object with id:", dataCopy.notifId);
                notification.tracked = true; // Keep object alive in QML
                service.notificationObjectMap[String(dataCopy.notifId)] = notification;
                service.activeNotifications.append(dataCopy);
            }

            // Add to history
            var notifData = {
                summary: dataCopy.summary,
                body: dataCopy.body,
                appName: dataCopy.appName,
                id: dataCopy.notifId,
                timestamp: new Date().getTime(),
                read: false
            };

            var newHistory = [notifData];
            var limit = 50;
            for (var i = 0; i < service.allNotifications.length && i < limit; i++) {
                newHistory.push(service.allNotifications[i]);
            }
            service.allNotifications = newHistory;
            service.unreadCount++;

            // Persist
            saveProcess.command = ["qs-tools", "notifications", "save",
                "--id", String(notifData.id),
                "--app-name", notifData.appName || "",
                "--summary", notifData.summary || "",
                "--body", notifData.body || "",
                "--image-path", notification.imagePath || ""
            ];
            saveProcess.running = true;
        }
    }

    // ──── Public API ────
    function toggleRead(id) {
        var list = service.allNotifications;
        var newList = [];
        var changed = false;

        for (var i = 0; i < list.length; i++) {
            var item = list[i];
            if (item.id == id) {
                var newItem = Object.assign({}, item);
                newItem.read = !newItem.read;
                newList.push(newItem);
                changed = true;
            } else {
                newList.push(item);
            }
        }

        if (changed) {
            service.allNotifications = newList;
            saveProcess.command = ["qs-tools", "notifications", "mark_read", "--id", String(id)];
            saveProcess.running = true;
        }
    }

    function deleteNotification(id) {
        var list = service.allNotifications;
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
            service.allNotifications = newList;
            var unread = 0;
            for (var j = 0; j < newList.length; j++) {
                if (!newList[j].read) unread++;
            }
            service.unreadCount = unread;
            saveProcess.command = ["qs-tools", "notifications", "delete", "--id", String(id)];
            saveProcess.running = true;
        }
    }

    function clearAll() {
        service.allNotifications = [];
        service.unreadCount = 0;
        saveProcess.command = ["qs-tools", "notifications", "clear"];
        saveProcess.running = true;
    }

    function clearOlderThan(minutes) {
        var cutoff = new Date().getTime() - (minutes * 60 * 1000);
        var kept = [];
        var unread = 0;
        for (var i = 0; i < service.allNotifications.length; i++) {
            var n = service.allNotifications[i];
            if (n.timestamp >= cutoff) {
                kept.push(n);
                if (!n.read) unread++;
            }
        }
        service.allNotifications = kept;
        service.unreadCount = unread;
        dumpProcess.command = ["qs-tools", "notifications", "dump", "--data", JSON.stringify(kept)];
        dumpProcess.running = true;
    }

    function copyText(text) {
        saveProcess.command = ["qs-tools", "notifications", "copy", "--text", text];
        saveProcess.running = true;
    }

    function dismissActiveNotification(id) {
        for (var i = 0; i < activeNotifications.count; i++) {
            if (activeNotifications.get(i).notifId === id) {
                activeNotifications.remove(i);
                break;
            }
        }
        var notif = service.notificationObjectMap[String(id)];
        if (notif) {
            notif.tracked = false; // release reference
            delete service.notificationObjectMap[String(id)];
        }
    }

    function activateNotification(id) {
        var strId = String(id);
        var notif = service.notificationObjectMap[strId];
        if (!notif) {
            console.log("[NotificationService] Activating failed: notif " + strId + " not found in map. Keys:", Object.keys(service.notificationObjectMap));
            return;
        }

        console.log("[NotificationService] Activating:", notif.summary);

        var activated = false;

        // 1. Try default action
        if (notif.actions && notif.actions["default"]) {
            notif.invokeAction("default");
            activated = true;
        } 
        
        // 2. Fallback to Desktop Entries
        if (!activated) {
            var appName = (notif.desktopEntry || notif.appName || "").toLowerCase();
            if (appName) {
                var apps = DesktopEntries.applications.values;
                for (var i = 0; i < apps.length; i++) {
                    var app = apps[i];
                    var name = app.name.toLowerCase();
                    var genericName = (app.genericName || "").toLowerCase();
                    var desktopId = (app.desktopId || "").toLowerCase();
                    
                    if (desktopId.includes(appName) || name.includes(appName) || appName.includes(name)) {
                        console.log("[NotificationService] Launching fallback app:", app.name);
                        app.execute();
                        activated = true;
                        break;
                    }
                }
            }
        }

        // 3. Fallback to first available action
        if (!activated && notif.actions) {
            var actionKeys = Object.keys(notif.actions);
            if (actionKeys.length > 0 && actionKeys[0] !== "default") {
                notif.invokeAction(actionKeys[0]);
                activated = true;
            }
        }

        dismissActiveNotification(id);
    }

    function markAllRead() {
        var list = service.allNotifications;
        var newList = [];
        var changed = false;
        for (var i = 0; i < list.length; i++) {
            var item = list[i];
            if (!item.read) {
                var newItem = Object.assign({}, item);
                newItem.read = true;
                newList.push(newItem);
                changed = true;
            } else {
                newList.push(item);
            }
        }

        if (changed) {
            service.allNotifications = newList;
            service.unreadCount = 0;
            dumpProcess.command = ["qs-tools", "notifications", "dump", "--data", JSON.stringify(newList)];
            dumpProcess.running = true;
        }
    }

    function activateHistoryNotification(id, appName) {
        var activated = false;
        
        // Dismiss it from active popups if it is there
        dismissActiveNotification(id);
        
        // Mark it as read
        var list = service.allNotifications;
        for (var i = 0; i < list.length; i++) {
            if (list[i].id == id) {
                if (!list[i].read) {
                    toggleRead(id);
                }
                break;
            }
        }

        // Launch app by appName fallback
        if (appName) {
            var appLower = appName.toLowerCase();
            var apps = DesktopEntries.applications.values;
            for (var i = 0; i < apps.length; i++) {
                var app = apps[i];
                var name = app.name.toLowerCase();
                var genericName = (app.genericName || "").toLowerCase();
                var desktopId = (app.desktopId || "").toLowerCase();
                
                if (desktopId.includes(appLower) || name.includes(appLower) || appLower.includes(name)) {
                    console.log("[NotificationService] Launching history app fallback:", app.name);
                    app.execute();
                    activated = true;
                    break;
                }
            }
        }
    }

    function toggleDnd() {
        service.dndEnabled = !service.dndEnabled;
    }

    // ──── Processes ────
    Process {
        id: loadProcess
        command: ["qs-tools", "notifications", "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    if (Array.isArray(loaded)) {
                        service.allNotifications = loaded;
                        var unread = 0;
                        for (var i = 0; i < loaded.length; i++) {
                            if (!loaded[i].read) unread++;
                        }
                        service.unreadCount = unread;
                    }
                } catch (e) {
                    console.log("[NotificationService] Failed to parse:", e);
                }
            }
        }
    }

    Process {
        id: saveProcess
    }

    Process {
        id: dumpProcess
    }

    // ──── Init ────
    Component.onCompleted: {
        loadProcess.running = true;
    }
}
