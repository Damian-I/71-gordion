import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property var updateList: []
    property int updateCount: 0
    property date lastCheckTime: new Date()
    property bool checking: false


    // ──── Public API ────
    function checkUpdates() {
        if (service.checking) return;
        service.checking = true;
        checkProcess.running = true;
    }

    function runUpdates(packages) {
        var cmd = ["qs-tools", "updates", "update"];
        if (packages && packages.length > 0) {
            cmd = cmd.concat(packages);
        }
        updateProcess.command = cmd;
        updateProcess.running = true;
    }

    // ──── Processes ────
    Process {
        id: checkProcess
        command: ["qs-tools", "updates", "check"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var updates = JSON.parse(data);
                    if (Array.isArray(updates)) {
                        service.updateList = updates;
                        service.updateCount = updates.length;
                        service.lastCheckTime = new Date();
                        console.log("[UpdateService] Found", updates.length, "updates");
                    }
                } catch (e) {
                    console.log("[UpdateService] Error parsing updates:", e);
                }
                service.checking = false;
            }
        }
        onExited: (exitCode) => {
            service.checking = false;
        }
    }

    Process {
        id: updateProcess
        onExited: {
            console.log("[UpdateService] Update process finished, rechecking...");
            service.checkUpdates();
        }
    }

    // ──── Periodic check (every hour) ────
    Timer {
        interval: 3600000
        running: true
        repeat: true
        onTriggered: service.checkUpdates()
    }

    // ──── Auto-check on startup ────
    Component.onCompleted: {
        checkUpdates();
    }
}
