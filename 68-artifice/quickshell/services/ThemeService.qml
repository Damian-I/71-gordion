import QtQuick
import Quickshell.Io
import qs.theme as Theme

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Process to read the JSON file via cat ────
    Process {
        id: readThemeProcess
        command: ["cat", Theme.Theme.themeColorsPath]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var colors = JSON.parse(data.trim());
                    Theme.Theme.loadTheme(colors);
                } catch (e) {
                    console.log("[ThemeService] Error parsing theme_colors.json:", e, "data:", data);
                }
            }
        }
        stderr: SplitParser {
            onRead: data => console.log("[ThemeService] cat error:", data)
        }
    }

    // ──── Public API ────
    function reload() {
        readThemeProcess.running = false;
        reloadDelayTimer.restart();
    }

    Timer {
        id: reloadDelayTimer
        interval: 300
        repeat: false
        onTriggered: {
            readThemeProcess.running = true;
        }
    }

    // ──── Load on startup ────
    Component.onCompleted: {
        readThemeProcess.running = true;
    }
}
