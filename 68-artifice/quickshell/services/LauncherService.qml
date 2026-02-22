import QtQuick
import Quickshell
import Quickshell.Io

pragma Singleton

QtObject {
    id: launcherService

    // ──── Exposed Data ────
    property var emojiResults: []
    property var scriptList: []
    property bool scriptsLoaded: false

    // ──── API Methods ────
    
    function searchEmoji(query) {
        if (query.length > 0) {
            emojiSearchProcess.command = ["qs-tools", "emoji", "search", query];
            emojiSearchProcess.running = true;
        }
    }

    function copyEmoji(emoji) {
        emojiCopyProcess.command = ["wl-copy", emoji];
        emojiCopyProcess.running = true;
    }

    function loadScripts() {
        if (!scriptsLoaded) {
            scriptListProcess.running = true;
        }
    }

    function runScript(scriptName) {
        scriptRunProcess.command = ["/home/zemmy/.local/bin/" + scriptName];
        scriptRunProcess.running = true;
    }

    function searchWeb(query) {
        if (query.trim().length === 0) return;
        var encoded = encodeURIComponent(query.trim());
        webSearchProcess.command = ["bash", "-c",
            "if hyprctl clients -j | grep -q '\"class\": \"chromium\"'; then " +
            "  chromium 'https://www.google.com/search?q=" + encoded + "'; " +
            "else " +
            "  chromium --new-window 'https://www.google.com/search?q=" + encoded + "'; " +
            "fi"
        ];
        webSearchProcess.running = true;
    }

    // ──── Private Processes ────

    property var _emojiSearchProcess: Process {
        id: emojiSearchProcess
        stdout: SplitParser {
            onRead: data => {
                try {
                    launcherService.emojiResults = JSON.parse(data);
                } catch (e) {
                    launcherService.emojiResults = [];
                }
            }
        }
    }

    property var _emojiCopyProcess: Process {
        id: emojiCopyProcess
    }

    property var _scriptListProcess: Process {
        id: scriptListProcess
        command: ["bash", "-c", "ls ~/.local/bin/"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                launcherService.scriptList = data.trim().split("\n").filter(function(s) { return s.length > 0; });
                launcherService.scriptsLoaded = true;
            }
        }
    }

    property var _scriptRunProcess: Process {
        id: scriptRunProcess
    }

    property var _webSearchProcess: Process {
        id: webSearchProcess
    }
}
