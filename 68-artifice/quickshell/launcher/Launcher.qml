import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme

PanelWindow {
    id: launcher
    visible: false

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-launcher"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: Theme.Theme.overlayColor

    // ──── Mode detection ────
    readonly property string rawText: searchInput.text
    readonly property string currentMode: {
        if (rawText.startsWith("e ")) return "emoji";
        if (rawText.startsWith("web ")) return "web";
        if (rawText.startsWith("> ")) return "scripts";
        return "apps";
    }
    readonly property string modeQuery: {
        if (currentMode === "emoji") return rawText.substring(2);
        if (currentMode === "web") return rawText.substring(4);
        if (currentMode === "scripts") return rawText.substring(2);
        return rawText;
    }

    // ──── Emoji data ────
    property var emojiResults: []
    property var allEmojis: []
    property bool emojisLoaded: false

    // ──── Script data ────
    property var scriptList: []
    property bool scriptsLoaded: false

    IpcHandler {
        target: "launcher"
        function toggle() { launcher.visible = !launcher.visible; }
        function open() { launcher.visible = true; }
        function close() { launcher.visible = false; }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: launcher.visible = false
    }

    Rectangle {
        id: launcherRect
        anchors.centerIn: parent
        width: Theme.Theme.launcherWidth
        height: Theme.Theme.launcherHeight
        color: Theme.Theme.background
        radius: Theme.Theme.radiusXLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth * 2

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Column {
            anchors.fill: parent
            anchors.margins: Theme.Theme.launcherPadding
            spacing: Theme.Theme.spacingLarge

            // ──── Search bar ────
            Rectangle {
                width: parent.width
                height: Theme.Theme.launcherSearchHeight
                color: Theme.Theme.surface
                radius: Theme.Theme.radiusLarge

                Row {
                    anchors.fill: parent
                    anchors.margins: Theme.Theme.spacingLarge
                    spacing: Theme.Theme.spacingSmall

                    // Mode badge
                    Rectangle {
                        visible: launcher.currentMode !== "apps"
                        width: visible ? modeBadgeText.implicitWidth + 16 : 0
                        height: parent.height - 4
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Theme.Theme.radiusSmall
                        color: {
                            if (launcher.currentMode === "emoji") return Qt.rgba(0.98, 0.74, 0.18, 0.2);
                            if (launcher.currentMode === "web") return Qt.rgba(0.35, 0.6, 0.95, 0.2);
                            if (launcher.currentMode === "scripts") return Qt.rgba(0.6, 0.85, 0.45, 0.2);
                            return "transparent";
                        }

                        Text {
                            id: modeBadgeText
                            anchors.centerIn: parent
                            text: {
                                if (launcher.currentMode === "emoji") return "😀 Emoji";
                                if (launcher.currentMode === "web") return "🌐 Web";
                                if (launcher.currentMode === "scripts") return "⚡ Scripts";
                                return "";
                            }
                            font.pixelSize: Theme.Theme.fontSizeSmall
                            font.bold: true
                            color: Theme.Theme.text
                        }
                    }

                    TextInput {
                        id: searchInput
                        width: parent.width - (launcher.currentMode !== "apps" ? modeBadgeText.implicitWidth + 16 + Theme.Theme.spacingSmall : 0)
                        height: parent.height
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        verticalAlignment: TextInput.AlignVCenter
                        focus: launcher.visible
                        clip: true

                        onTextChanged: {
                            resultListView.currentIndex = 0;
                            if (launcher.currentMode === "emoji" && launcher.modeQuery.length > 0) {
                                emojiSearchProcess.command = ["qs-tools", "emoji", "search", launcher.modeQuery];
                                emojiSearchProcess.running = true;
                            }
                        }

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                launcher.visible = false;
                            } else if (event.key === Qt.Key_Down) {
                                resultListView.incrementCurrentIndex();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Up) {
                                resultListView.decrementCurrentIndex();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Return) {
                                launcher._executeCurrentItem();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Tab) {
                                // Quick prefix shortcuts
                                if (searchInput.text === "e") { searchInput.text = "e "; event.accepted = true; }
                                else if (searchInput.text === "w" || searchInput.text === "we" || searchInput.text === "web") { searchInput.text = "web "; event.accepted = true; }
                                else if (searchInput.text === ">") { searchInput.text = "> "; event.accepted = true; }
                            }
                        }

                        Text {
                            visible: searchInput.text.length === 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Search apps...    e emoji · web search · > scripts"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeLarge
                        }
                    }
                }
            }

            // ──── Results list ────
            ListView {
                id: resultListView
                width: parent.width
                height: parent.height - Theme.Theme.launcherSearchHeight - Theme.Theme.spacingLarge
                clip: true
                spacing: 2

                model: launcher._currentModel()

                delegate: LauncherItem {
                    isSelected: resultListView.currentIndex === index
                    title: launcher._delegateTitle(modelData)
                    subtitle: launcher._delegateSubtitle(modelData)
                    icon: launcher._delegateIcon(modelData)
                    iconText: launcher._delegateIconText(modelData)
                    useImageIcon: launcher.currentMode === "apps"
                    imageSource: launcher.currentMode === "apps" && modelData.icon ? Quickshell.iconPath(modelData.icon) : ""
                    leftBadge: launcher._delegateBadge(modelData)
                    accentColor: launcher._modeColor()

                    onEntered: resultListView.currentIndex = index
                    onClicked: launcher._executeItem(modelData)
                }

                Text {
                    visible: resultListView.count === 0
                    anchors.centerIn: parent
                    text: {
                        if (launcher.currentMode === "emoji" && launcher.modeQuery.length === 0) return "Type to search emojis...";
                        if (launcher.currentMode === "web") return launcher.modeQuery.length > 0 ? "Press Enter to search: \"" + launcher.modeQuery + "\"" : "Type your search query...";
                        if (launcher.currentMode === "scripts") return "No matching scripts";
                        return "No results";
                    }
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }

                // Web search hint when in web mode with a query
                Rectangle {
                    visible: launcher.currentMode === "web" && launcher.modeQuery.length > 0
                    anchors.centerIn: parent
                    width: parent.width * 0.7
                    height: 80
                    color: Theme.Theme.surface
                    radius: Theme.Theme.radiusLarge

                    Column {
                        anchors.centerIn: parent
                        spacing: Theme.Theme.spacingSmall

                        Text {
                            text: "🌐 Search the web"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        Text {
                            text: "\"" + launcher.modeQuery + "\""
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        Text {
                            text: "Press Enter to open in browser"
                            color: Theme.Theme.primary
                            font.pixelSize: Theme.Theme.fontSizeSmall
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }
            }
        }
    }

    // ──── Helper functions ────

    function _currentModel() {
        if (currentMode === "emoji") return emojiResults;
        if (currentMode === "web") return [];
        if (currentMode === "scripts") return _filteredScripts();
        return _filteredApps();
    }

    function _filteredApps() {
        var apps = DesktopEntries.applications;
        if (modeQuery.length === 0) return apps;
        var filtered = [];
        var search = modeQuery.toLowerCase();
        for (var i = 0; i < apps.values.length; i++) {
            var app = apps.values[i];
            var name = app.name.toLowerCase();
            var desc = (app.genericName || "").toLowerCase();
            if (name.includes(search) || desc.includes(search)) {
                filtered.push(app);
            }
        }
        return filtered;
    }

    function _filteredScripts() {
        if (modeQuery.length === 0) return scriptList;
        var search = modeQuery.toLowerCase();
        return scriptList.filter(function(s) {
            return s.toLowerCase().includes(search);
        });
    }

    function _modeColor() {
        if (currentMode === "emoji") return "#f5bd2f";
        if (currentMode === "web") return "#5a9af5";
        if (currentMode === "scripts") return "#9ad65b";
        return Theme.Theme.primary;
    }

    // ──── Delegate data helpers ────

    function _delegateTitle(modelData) {
        if (currentMode === "emoji") return (modelData.e || "") + "  " + (modelData.n || "");
        if (currentMode === "scripts") return modelData;
        return modelData.name || "";
    }

    function _delegateSubtitle(modelData) {
        if (currentMode === "emoji") return "";
        if (currentMode === "scripts") return "~/.local/bin/" + modelData;
        return modelData.genericName || "";
    }

    function _delegateIcon(modelData) {
        if (currentMode === "emoji") return modelData.e || "";
        if (currentMode === "scripts") return "⚡";
        return "";
    }

    function _delegateIconText(modelData) {
        if (currentMode === "apps") return (modelData.name || "?").charAt(0).toUpperCase();
        return "";
    }

    function _delegateBadge(modelData) {
        return "";
    }

    // ──── Actions ────

    function _executeCurrentItem() {
        if (currentMode === "web") {
            _webSearch(modeQuery);
            return;
        }
        if (resultListView.currentIndex >= 0 && resultListView.currentIndex < resultListView.count) {
            var model = resultListView.model;
            if (Array.isArray(model)) {
                _executeItem(model[resultListView.currentIndex]);
            } else if (model.values) {
                _executeItem(model.values[resultListView.currentIndex]);
            }
        }
    }

    function _executeItem(modelData) {
        if (currentMode === "emoji") {
            // Copy emoji to clipboard
            emojiCopyProcess.command = ["wl-copy", modelData.e];
            emojiCopyProcess.running = true;
            launcher.visible = false;
            searchInput.text = "";
        } else if (currentMode === "scripts") {
            scriptRunProcess.command = ["/home/zemmy/.local/bin/" + modelData];
            scriptRunProcess.running = true;
            launcher.visible = false;
            searchInput.text = "";
        } else {
            // App mode
            modelData.execute();
            launcher.visible = false;
            searchInput.text = "";
        }
    }

    function _webSearch(query) {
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
        launcher.visible = false;
        searchInput.text = "";
    }

    // ──── Processes ────

    Process {
        id: emojiSearchProcess
        stdout: SplitParser {
            onRead: data => {
                try {
                    launcher.emojiResults = JSON.parse(data);
                } catch (e) {
                    launcher.emojiResults = [];
                }
            }
        }
    }

    Process {
        id: emojiCopyProcess
    }

    Process {
        id: scriptListProcess
        command: ["bash", "-c", "ls ~/.local/bin/"]
        stdout: SplitParser {
            splitMarker: ""
            onRead: data => {
                launcher.scriptList = data.trim().split("\n").filter(function(s) { return s.length > 0; });
                launcher.scriptsLoaded = true;
            }
        }
    }

    Process {
        id: scriptRunProcess
    }

    Process {
        id: webSearchProcess
    }

    // ──── Lifecycle ────

    onVisibleChanged: {
        if (visible) {
            searchInput.text = "";
            searchInput.forceActiveFocus();
            resultListView.currentIndex = 0;

            // Load scripts list
            if (!scriptsLoaded) {
                scriptListProcess.running = true;
            }
        }
    }
}
