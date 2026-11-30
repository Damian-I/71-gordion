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

    // ──── Process to generate theme from current wallpaper ────
    Process {
        id: generateThemeProcess
        command: ["qs-tools", "wallpaper", "generate-theme"]
        onExited: {
            service.reload();
        }
    }

    // ──── Process to update Discord theme ────
    Process {
        id: updateDiscordProcess
        command: ["qs-tools", "discord", "update"]
    }

    function reload() {
        Theme.Theme.reloadTheme();
    }
}
