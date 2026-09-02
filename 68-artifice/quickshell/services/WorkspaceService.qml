import QtQuick
import Quickshell
import Quickshell.Io

pragma Singleton

QtObject {
    id: workspaceService

    function toggleOverview() {
        openOverviewProcess.running = true;
    }

    property var _openOverviewProcess: Process {
        id: openOverviewProcess
        command: ["qs", "ipc", "call", "overview", "toggle"]
        stdout: SplitParser { onRead: data => console.log("Overview IPC stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("Overview IPC stderr:", data) }
    }
}
