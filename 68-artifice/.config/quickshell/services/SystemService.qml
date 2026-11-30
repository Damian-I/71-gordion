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
    property var networkData: ({})
    property bool obsRecording: false
    property bool obsStreaming: false

    Process {
        id: sysmonProcess
        command: ["qs-tools", "sysmon"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                var trimmed = data.trim();
                if (!trimmed) return;

                try {
                    var parsed = JSON.parse(trimmed);
                    if (parsed.cpu !== undefined) {
                        service.cpuUsage = parsed.cpu;
                    }
                    if (parsed.network !== undefined) {
                        service.networkData = parsed.network;
                    }
                    if (parsed.obs_recording !== undefined) {
                        service.obsRecording = parsed.obs_recording;
                    }
                    if (parsed.obs_streaming !== undefined) {
                        service.obsStreaming = parsed.obs_streaming;
                    }
                    if (parsed.ram_used !== undefined && parsed.ram_total !== undefined && parsed.ram_total > 0) {
                        service.ramUsage = (parsed.ram_used / parsed.ram_total) * 100;
                        service.ramText = (parsed.ram_used / 1024).toFixed(1) + " / " + (parsed.ram_total / 1024).toFixed(1) + " GB";
                    }
                    if (parsed.uptime !== undefined) {
                        var seconds = Math.floor(parsed.uptime);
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
                } catch (e) {
                    console.error("Failed to parse sysmon output: " + e);
                }
            }
        }
    }

    Component.onCompleted: {
        sysmonProcess.running = true;
    }
}
