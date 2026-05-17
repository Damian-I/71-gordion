import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    property string uptimeText: "..."
    property double cpuUsage: 0
    property double ramUsage: 0
    property string ramText: "..."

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

    Process {
        id: resourceProcess
        command: ["sh", "-c", "top -bn1 | grep 'Cpu(s)' | awk '{print 100 - $8}'; free -m | awk 'NR==2{print $3, $2}'"]
        stdout: SplitParser {
            onRead: data => {
                var trimmed = data.trim();
                if (!trimmed) return;
                
                var parts = trimmed.split(/\s+/);
                if (parts.length === 2) {
                    var used = parseInt(parts[0]);
                    var total = parseInt(parts[1]);
                    if (!isNaN(used) && !isNaN(total) && total > 0) {
                        service.ramUsage = (used / total) * 100;
                        service.ramText = (used / 1024).toFixed(1) + " / " + (total / 1024).toFixed(1) + " GB";
                    }
                } else if (parts.length === 1) {
                    var cpu = parseFloat(parts[0]);
                    if (!isNaN(cpu)) {
                        service.cpuUsage = cpu;
                    }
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

    Timer {
        interval: 3000 // Update resource monitors every 3 seconds
        running: true
        repeat: true
        onTriggered: resourceProcess.running = true
    }

    Component.onCompleted: {
        uptimeProcess.running = true;
        resourceProcess.running = true;
    }
}
