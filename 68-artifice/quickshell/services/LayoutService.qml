import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

pragma Singleton

Item {
    id: layoutService
    visible: false

    property string currentLayout: "dwindle"
    property bool isScroller: currentLayout === "scrolling"

    function toggleLayout() {
        toggleProcess.command = ["qs-tools", "layout", "toggle"];
        toggleProcess.running = true;
    }

    function checkLayout() {
        queryProcess.running = true;
    }

    Process {
        id: queryProcess
        command: ["qs-tools", "layout", "status"]
        stdout: SplitParser {
            onRead: data => {
                var layoutStr = data.trim();
                if (layoutStr.length > 0) {
                    layoutService.currentLayout = layoutStr;
                }
            }
        }
    }

    Process {
        id: toggleProcess
        onExited: (exitCode, exitStatus) => {
            layoutService.checkLayout();
        }
    }

    // Listens in real-time to Hyprland's IPC socket events without polling timers
    Socket {
        path: Hyprland.eventSocketPath
        parser: SplitParser {
            onRead: data => {
                if (data.startsWith("configreloaded>>") || data.startsWith("workspace>>")) {
                    layoutService.checkLayout();
                }
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: layoutService.checkLayout()
    }

    Component.onCompleted: {
        checkLayout();
    }
}
