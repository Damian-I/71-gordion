import QtQuick
import Quickshell.Io

Item {
    id: root
    visible: false

    property bool ccVisible: false
    property bool busy: false
    property string page: "overview"
    property string message: ""

    property bool utilityVisible: false
    property string utilityPage: ""
    property var utilityScreen: null

    property var infoRows: []
    property var keybindRows: []

    readonly property var actions: [
        { "id": "restart-quickshell", "label": "Restart Quickshell" },
        { "id": "reload-wallpaper", "label": "Reload Wallpaper" },
        { "id": "restart-networkmanager", "label": "Restart NetworkManager" },
        { "id": "open-wallpapers", "label": "Wallpaper Folder" },
        { "id": "dependency-check", "label": "Dependency Check" }
    ]

    property string pendingAction: ""
    property bool actionSucceeded: false

    function open() {
        root.ccVisible = true;
        root.openOverview();
    }

    function close() {
        root.ccVisible = false;
        root.page = "overview";
        root.message = "";
    }

    function toggle() {
        if (root.ccVisible) root.close();
        else root.open();
    }

    function openOverview() {
        root.page = "overview";
        root.message = "";
    }

    function openActions() {
        root.page = "actions";
        root.message = "";
    }

    function openAppearance() {
        root.page = "appearance";
        root.message = "";
    }

    function openKeybinds(screen) {
        root.utilityScreen = screen;
        root.utilityPage = "keybinds";
        root.utilityVisible = true;
        root.message = "Loading keybinds...";
        keybindsProcess.running = true;
    }

    function openInfo(screen) {
        root.utilityScreen = screen;
        root.utilityPage = "info";
        root.utilityVisible = true;
        root.message = "Loading system info...";
        infoProcess.running = true;
    }

    function closeUtility() {
        root.utilityVisible = false;
        root.utilityPage = "";
        root.utilityScreen = null;
        root.message = "";
    }

    function runAction(actionId) {
        if (root.busy) return;

        root.busy = true;
        root.pendingAction = actionId;
        root.actionSucceeded = false;
        root.message = "Running " + actionId + "...";
        actionProcess.command = ["qs-tools", "controlcenter", "actions", actionId];
        actionProcess.running = true;
    }

    function parseRows(text, names) {
        var rows = [];
        var lines = text.trim().split("\n");
        for (var i = 0; i < lines.length; i++) {
            if (lines[i].trim().length === 0) continue;
            var fields = lines[i].split("\t");
            var row = {};
            for (var f = 0; f < names.length; f++) {
                row[names[f]] = fields.length > f ? fields[f] : "";
            }
            rows.push(row);
        }
        return rows;
    }

    Process {
        id: keybindsProcess
        command: ["qs-tools", "controlcenter", "keybinds"]
        running: false
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.keybindRows = root.parseRows(data, ["keys", "description"]);
                root.message = root.keybindRows.length + " keybinds";
            }
        }
    }

    Process {
        id: infoProcess
        command: ["qs-tools", "controlcenter", "info"]
        running: false
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.infoRows = root.parseRows(data, ["label", "value"]);
                root.message = "";
            }
        }
    }

    Process {
        id: actionProcess
        command: ["sh", "-c", "exit 0"]
        running: false

        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                root.actionSucceeded = data.trim().indexOf("action\t") === 0
                    || data.trim().length > 0;
            }
        }

        onExited: function(exitCode, exitStatus) {
            root.busy = false;
            if (exitCode === 0) {
                root.message = root.pendingAction === "dependency-check"
                    ? "" : "Done";
                if (root.pendingAction === "dependency-check") {
                    root.page = "depcheck";
                }
            } else {
                root.message = "Failed: " + root.pendingAction;
            }
            root.pendingAction = "";
        }
    }
}
