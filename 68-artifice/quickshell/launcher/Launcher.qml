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

    // ──── Layout ────
    property bool gridMode: false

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
                        width: visible ? modeBadgeText.implicitWidth + Theme.Theme.spacingLarge + 1 : 0
                        height: parent.height - Theme.Theme.spacingSmall
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Theme.Theme.radiusSmall
                        color: {
                            if (launcher.currentMode === "emoji") return Qt.rgba(Theme.Theme.modeEmoji.r, Theme.Theme.modeEmoji.g, Theme.Theme.modeEmoji.b, Theme.Theme.overlayOpacity);
                            if (launcher.currentMode === "web") return Qt.rgba(Theme.Theme.modeWeb.r, Theme.Theme.modeWeb.g, Theme.Theme.modeWeb.b, Theme.Theme.overlayOpacity);
                            if (launcher.currentMode === "scripts") return Qt.rgba(Theme.Theme.modeScripts.r, Theme.Theme.modeScripts.g, Theme.Theme.modeScripts.b, Theme.Theme.overlayOpacity);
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
                        width: parent.width - (launcher.currentMode !== "apps" ? modeBadgeText.implicitWidth + 16 + Theme.Theme.spacingSmall : 0) - layoutToggle.width - Theme.Theme.spacingSmall
                        height: parent.height
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        verticalAlignment: TextInput.AlignVCenter
                        focus: launcher.visible
                        clip: true

                        onTextChanged: {
                            launcher._resetIndex();
                            if (launcher.currentMode === "emoji" && launcher.modeQuery.length > 0) {
                                emojiSearchProcess.command = ["qs-tools", "emoji", "search", launcher.modeQuery];
                                emojiSearchProcess.running = true;
                            }
                        }

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                launcher.visible = false;
                            } else if (event.key === Qt.Key_Down) {
                                launcher._navDown();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Up) {
                                launcher._navUp();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Right && launcher.gridMode) {
                                launcher._navRight();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Left && launcher.gridMode) {
                                launcher._navLeft();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Return) {
                                launcher._executeCurrentItem();
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Tab) {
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

                    // ──── Layout toggle ────
                    Rectangle {
                        id: layoutToggle
                        width: parent.height - 4
                        height: parent.height - 4
                        anchors.verticalCenter: parent.verticalCenter
                        radius: Theme.Theme.radiusSmall
                        color: layoutToggleMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: launcher.gridMode ? "☰" : "󰝘"
                            font.pixelSize: Theme.Theme.fontSizeDate
                            color: Theme.Theme.textMuted
                        }

                        MouseArea {
                            id: layoutToggleMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: launcher.gridMode = !launcher.gridMode
                        }
                    }
                }
            }

            // ──── Results area ────
            Item {
                width: parent.width
                height: parent.height - Theme.Theme.launcherSearchHeight - Theme.Theme.spacingLarge

                // ──── List View ────
                ListView {
                    id: resultListView
                    visible: !launcher.gridMode
                    anchors.fill: parent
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
                }

                // ──── Grid View ────
                GridView {
                    id: resultGridView
                    visible: launcher.gridMode
                    anchors.fill: parent
                    clip: true
                    cellWidth: Math.floor(width / Math.max(1, Math.floor(width / Theme.Theme.launcherGridCellWidth)))
                    cellHeight: Theme.Theme.launcherGridCellHeight

                    model: launcher._currentModel()

                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: resultGridView.cellWidth
                        height: resultGridView.cellHeight

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: Theme.Theme.spacingTiny + 1
                            radius: Theme.Theme.radiusMedium
                            color: resultGridView.currentIndex === index
                                 ? Theme.Theme.surfaceVariant
                                 : "transparent"


                            // Accent dot
                            Rectangle {
                                visible: resultGridView.currentIndex === index
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Theme.Theme.spacingSmall - 1
                                width: Theme.Theme.launcherAccentDotWidth
                                height: Theme.Theme.launcherAccentDotHeight
                                radius: Theme.Theme.spacingTiny
                                color: launcher._modeColor()
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: Theme.Theme.spacingSmall + 1

                                Item {
                                    width: Theme.Theme.appIconSize
                                    height: Theme.Theme.appIconSize
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    Image {
                                        id: gridIcon
                                        visible: launcher.currentMode === "apps" && source !== ""
                                        anchors.fill: parent
                                        source: launcher.currentMode === "apps" && modelData.icon ? Quickshell.iconPath(modelData.icon) : ""
                                        sourceSize.width: Theme.Theme.appIconSize
                                        sourceSize.height: Theme.Theme.appIconSize
                                    }

                                    Rectangle {
                                        visible: launcher.currentMode !== "apps" || gridIcon.status !== Image.Ready
                                        anchors.fill: parent
                                        color: resultGridView.currentIndex === index
                                             ? Qt.rgba(launcher._modeColor().r, launcher._modeColor().g, launcher._modeColor().b, Theme.Theme.selectionOpacity)
                                             : Theme.Theme.surfaceVariant
                                        radius: Theme.Theme.radiusSmall

                                        Text {
                                            anchors.centerIn: parent
                                            text: launcher._delegateIcon(modelData) !== "" ? launcher._delegateIcon(modelData) : launcher._delegateIconText(modelData)
                                            font.pixelSize: launcher._delegateIcon(modelData) !== "" ? Theme.Theme.launcherEmojiSize : Theme.Theme.fontSizeLarge
                                            font.bold: true
                                            color: Theme.Theme.text
                                        }
                                    }
                                }

                                Text {
                                    text: launcher.currentMode === "emoji" ? (modelData.n || "") : (launcher.currentMode === "scripts" ? modelData : (modelData.name || ""))
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeSmall
                                    font.bold: true
                                    width: resultGridView.cellWidth - Theme.Theme.spacingMedium - 2
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    anchors.horizontalCenter: parent.horizontalCenter
                                }
                            }

                            MouseArea {
                                id: gridItemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: resultGridView.currentIndex = index
                                onClicked: launcher._executeItem(modelData)
                            }
                        }
                    }
                }

                // ──── Empty state ────
                Text {
                    visible: launcher._currentModel().length === 0 && launcher.currentMode !== "web"
                    anchors.centerIn: parent
                    text: {
                        if (launcher.currentMode === "emoji" && launcher.modeQuery.length === 0) return "Type to search emojis...";
                        if (launcher.currentMode === "scripts") return "No matching scripts";
                        return "No results";
                    }
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }

                // Web search hint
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

                // Web empty
                Text {
                    visible: launcher.currentMode === "web" && launcher.modeQuery.length === 0
                    anchors.centerIn: parent
                    text: "Type your search query..."
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge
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
        if (currentMode === "emoji") return Theme.Theme.modeEmoji;
        if (currentMode === "web") return Theme.Theme.modeWeb;
        if (currentMode === "scripts") return Theme.Theme.modeScripts;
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

    // ──── Navigation helpers ────

    function _resetIndex() {
        resultListView.currentIndex = 0;
        resultGridView.currentIndex = 0;
    }

    function _navDown() {
        if (gridMode) {
            var cols = Math.max(1, Math.floor(resultGridView.width / resultGridView.cellWidth));
            var next = resultGridView.currentIndex + cols;
            if (next < resultGridView.count) resultGridView.currentIndex = next;
        } else {
            resultListView.incrementCurrentIndex();
        }
    }

    function _navUp() {
        if (gridMode) {
            var cols = Math.max(1, Math.floor(resultGridView.width / resultGridView.cellWidth));
            var next = resultGridView.currentIndex - cols;
            if (next >= 0) resultGridView.currentIndex = next;
        } else {
            resultListView.decrementCurrentIndex();
        }
    }

    function _navRight() {
        if (resultGridView.currentIndex < resultGridView.count - 1)
            resultGridView.currentIndex++;
    }

    function _navLeft() {
        if (resultGridView.currentIndex > 0)
            resultGridView.currentIndex--;
    }

    // ──── Actions ────

    function _executeCurrentItem() {
        if (currentMode === "web") {
            _webSearch(modeQuery);
            return;
        }
        var view = gridMode ? resultGridView : resultListView;
        var idx = view.currentIndex;
        if (idx < 0 || idx >= view.count) return;
        var items = _currentModel();
        var item;
        if (Array.isArray(items)) {
            item = items[idx];
        } else if (items && items.values) {
            item = items.values[idx];
        }
        if (item) _executeItem(item);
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
