import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property var clipboardHistory: []

    // ──── Script path ────
    readonly property string scriptPath: {
        var base = Qt.resolvedUrl("../scripts/clipboard_service.py").toString();
        return base.replace("file://", "");
    }

    // ──── Public API ────
    function copyItem(id) {
        // Stop any existing copy process (triggers onRunningChanged → restart watcher)
        clipboardCopyProcess.running = false;
        clipboardCopyProcess.command = ["python3", scriptPath, "copy", "--id", String(id)];
        clipboardCopyProcess.running = true;
    }

    function deleteItem(id) {
        clipboardManageProcess.command = ["python3", scriptPath, "delete", "--id", String(id)];
        clipboardManageProcess.running = true;
    }

    function clearHistory() {
        clipboardManageProcess.command = ["python3", scriptPath, "clear"];
        clipboardManageProcess.running = true;
    }

    function pinItem(id) {
        clipboardManageProcess.command = ["python3", scriptPath, "pin", "--id", String(id)];
        clipboardManageProcess.running = true;
    }

    function reload() {
        clipboardLoadProcess.running = true;
    }

    // ──── Processes ────
    Process {
        id: clipboardLoadProcess
        command: ["python3", service.scriptPath, "load"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var loaded = JSON.parse(data);
                    if (Array.isArray(loaded)) {
                        service.clipboardHistory = loaded;
                        console.log("[ClipboardService] Loaded", loaded.length, "items");
                    }
                } catch (e) {
                    console.log("[ClipboardService] Failed to parse:", e);
                }
            }
        }
    }

    Process {
        id: clipboardCopyProcess
        stdout: SplitParser { onRead: data => console.log("[ClipboardService] Copy stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("[ClipboardService] Copy error:", data) }

        onRunningChanged: {
            if (running) {
                clipboardWatcherDelayTimer.stop();
                clipboardWatchProcess.running = false;
                console.log("[ClipboardService] Copy started - pausing watcher");
            } else {
                console.log("[ClipboardService] Copy finished - restarting watcher in 500ms");
                clipboardWatcherDelayTimer.restart();
            }
        }
    }

    Process {
        id: clipboardManageProcess
        onExited: {
            console.log("[ClipboardService] Management action finished, reloading...");
            clipboardLoadProcess.running = true;
        }
        stdout: SplitParser { onRead: data => console.log("[ClipboardService] Manage stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("[ClipboardService] Manage error:", data) }
    }

    Timer {
        id: clipboardWatcherDelayTimer
        interval: 500
        repeat: false
        onTriggered: {
            console.log("[ClipboardService] Restarting clipboard watcher...");
            clipboardWatchProcess.running = true;
        }
    }

    Process {
        id: clipboardWatchProcess
        command: ["wl-paste", "--watch", "python3", service.scriptPath, "handle-change"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                console.log("[ClipboardService] Clipboard update:", data);
                clipboardLoadProcess.running = true;
            }
        }
        stderr: SplitParser {
            onRead: data => {
                console.log("[ClipboardService] Watcher error:", data);
            }
        }
    }

    // ──── Init ────
    Component.onCompleted: {
        clipboardLoadProcess.running = true;
    }
}
