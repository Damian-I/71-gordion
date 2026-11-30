import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

pragma Singleton

Item {
    id: service
    visible: false

    property var monitorList: []
    property string primaryOutput: ""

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
            "--position=" + position,
            "--scale", String(scale),
            "--transform", String(transform)
        ];
        setProcess.running = false;
        setProcess.running = true;
    }

    function setPrimary(output) {
        if (output === service.primaryOutput) return;
        primaryProcess.command = ["qs-tools", "monitors", "primary", "--output", output];
        primaryProcess.running = false;
        primaryProcess.running = true;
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
                        var list = JSON.parse(text);
                        var primary = "";
                        for (var i = 0; i < list.length; i++) {
                            if (list[i].primary) {
                                primary = list[i].output;
                                break;
                            }
                        }
                        service.primaryOutput = primary;
                        service.monitorList = list;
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

    Process {
        id: primaryProcess
        onExited: {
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
            if (event.name === "monitoradded" ||
                event.name === "monitorremoved" ||
                event.name === "monitorscheme") {
                service.refresh();
                service.monitorPositionsUpdated();
            }
        }
    }

    Component.onCompleted: {
        service.refresh();
    }
}
