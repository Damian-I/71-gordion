import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    property string uptimeText: "..."

    Process {
        id: uptimeProcess
        command: ["cat", "/proc/uptime"]
        stdout: SplitParser {
            onRead: data => {
                var seconds = Math.floor(parseFloat(data.split(" ")[0]));
                var days = Math.floor(seconds / 86400);
                var hours = Math.floor((seconds % 86400) / 3600);
                var mins = Math.floor((seconds % 3600) / 60);
                
                if (days > 0) {
                    service.uptimeText = days + "d " + hours + "h " + mins + "m";
                } else if (hours > 0) {
                    service.uptimeText = hours + "h " + mins + "m";
                } else {
                    service.uptimeText = mins + "m";
                }
            }
        }
    }

    Timer {
        interval: 60000 // Update every minute
        running: true
        repeat: true
        onTriggered: uptimeProcess.running = true
    }

    Component.onCompleted: uptimeProcess.running = true
}
