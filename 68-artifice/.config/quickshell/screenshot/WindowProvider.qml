import QtQuick
import Quickshell
import Quickshell.Io
import "lib/providers.js" as Providers

/**
 * Enumerates Hyprland windows in global coordinates for region-mode
 * window-snap. Emits `windowsReady` with an array of {x, y, w, h, z} once
 * the hyprctl queries complete. Falls back to an empty list on any error.
 */
Item {
    id: provider

    signal windowsReady(var rects)

    function refresh() {
        hyprMonitorsProc.running = true;
    }

    Process {
        id: hyprMonitorsProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { id: hyprMonitorsOut }
        onExited: (code) => {
            if (code !== 0) { provider.windowsReady([]); return; }
            hyprClientsProc.running = true;
        }
    }

    Process {
        id: hyprClientsProc
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector { id: hyprClientsOut }
        onExited: (code) => {
            if (code !== 0) { provider.windowsReady([]); return; }
            provider.windowsReady(
                Providers.parseHyprland(hyprMonitorsOut.text, hyprClientsOut.text));
        }
    }
}
