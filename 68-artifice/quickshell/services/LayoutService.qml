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
        toggleProcess.running = true;
    }

    function checkLayout() {
        queryProcess.running = true;
    }

    // Hyprland emits no event when the layout changes, so every toggle has to go through
    // this target (`qs ipc call layout toggle`); a keybind running `qs-tools` directly
    // would leave currentLayout stale until the next workspace change.
    IpcHandler {
        target: "layout"
        function toggle() { layoutService.toggleLayout(); }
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
        command: ["qs-tools", "layout", "toggle"]
        onExited: layoutService.checkLayout()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded" || event.name === "workspace")
                layoutService.checkLayout();
        }
    }

    Component.onCompleted: checkLayout()
}
