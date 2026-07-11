import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

pragma Singleton

Item {
    id: service
    visible: false

    property var monitorList: []

    signal monitorPositionsUpdated()

    function refresh() {
        listProcess.running = false;
        listProcess.running = true;
    }

    function setMonitor(output, mode, position, scale, transform) {
        if (transform === undefined) transform = 0;
        setProcess.command = [
            "qs-tools", "monitors", "set",
            "--output", output,
            "--mode", mode,
            "--position", position,
            "--scale", String(scale),
            "--transform", String(transform)
        ];
        setProcess.running = false;
        setProcess.running = true;
    }

    Process {
        id: listProcess
        command: ["qs-tools", "monitors", "list"]
        stdout: StdioCollector {
            id: collector
            onStreamFinished: {
                try {
                    var text = collector.text.trim();
                    if (text.length > 0) {
                        service.monitorList = JSON.parse(text);
                    }
                } catch (e) {
                    console.error("[MonitorService] Error parsing monitors:", e, "text was:", collector.text);
                }
            }
        }
    }

    Process {
        id: setProcess
        onExited: {
            // Refresh monitor list after updating config
            service.refresh();
            service.monitorPositionsUpdated();
        }
    }

    // Connect to Hyprland raw events to dynamically reload monitors when plugging/unplugging
    Connections {
        target: Hyprland

        function onRawEvent(event) {
            // Only react to actual monitor lifecycle events, not every event that
            // happens to mention "monitor" in its payload (e.g. workspace focus).
            if (event.startsWith("monitoradded>>") ||
                event.startsWith("monitorremoved>>") ||
                event.startsWith("monitorscheme>>")) {
                service.refresh();
                service.monitorPositionsUpdated();
            }
        }
    }

    Component.onCompleted: {
        service.refresh();
    }
}
