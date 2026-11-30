import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    property var clipboardHistory: []

    // A Process ignores `running = true` while it is running, so overlapping requests are
    // queued; otherwise a held Delete key or two quick copies would be dropped.
    property bool loadPending: false
    property var manageQueue: []

    function copyItem(id) {
        // Stopping a running copy triggers onRunningChanged below, which restarts the watcher.
        clipboardCopyProcess.running = false;
        clipboardCopyProcess.command = ["qs-tools", "clipboard", "copy", "--id", String(id)];
        clipboardCopyProcess.running = true;
    }

    function deleteItem(id) {
        runManage(["qs-tools", "clipboard", "delete", "--id", String(id)]);
    }

    function clearHistory() {
        runManage(["qs-tools", "clipboard", "clear"]);
    }

    function pinItem(id) {
        runManage(["qs-tools", "clipboard", "pin", "--id", String(id)]);
    }

    function reload() {
        if (clipboardLoadProcess.running) {
            loadPending = true;
            return;
        }
        clipboardLoadProcess.running = true;
    }

    function runManage(command) {
        manageQueue.push(command);
        if (!clipboardManageProcess.running) runNextManage();
    }

    function runNextManage() {
        if (manageQueue.length === 0) {
            reload();
            return;
        }
        clipboardManageProcess.command = manageQueue.shift();
        clipboardManageProcess.running = true;
    }

    Process {
        id: clipboardLoadProcess
        command: ["qs-tools", "clipboard", "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    if (Array.isArray(loaded)) service.clipboardHistory = loaded;
                } catch (e) {
                    console.log("[ClipboardService] Failed to parse:", e);
                }
            }
        }
        onExited: {
            if (service.loadPending) {
                service.loadPending = false;
                running = true;
            }
        }
    }

    // The watcher is paused while an item is copied back so that copy isn't recorded as a new entry.
    Process {
        id: clipboardCopyProcess
        stderr: SplitParser { onRead: data => console.log("[ClipboardService] Copy error:", data) }

        onRunningChanged: {
            if (running) {
                clipboardWatcherDelayTimer.stop();
                clipboardWatchProcess.running = false;
            } else {
                clipboardWatcherDelayTimer.restart();
            }
        }
    }

    Process {
        id: clipboardManageProcess
        onExited: service.runNextManage()
        stderr: SplitParser { onRead: data => console.log("[ClipboardService] Manage error:", data) }
    }

    Timer {
        id: clipboardWatcherDelayTimer
        interval: 500
        repeat: false
        onTriggered: clipboardWatchProcess.running = true
    }

    // handle-change prints a line only when the history changed (never clipboard contents).
    Process {
        id: clipboardWatchProcess
        command: ["wl-paste", "--watch", "qs-tools", "clipboard", "handle-change"]
        running: true
        stdout: SplitParser {
            onRead: data => service.reload()
        }
        stderr: SplitParser {
            onRead: data => console.log("[ClipboardService] Watcher error:", data)
        }
    }

    Component.onCompleted: reload()
}
