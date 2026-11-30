import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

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
    property string currentMode: "apps"
    readonly property string modeQuery: searchInput.text

    // ──── Calculator data ────
    property string calcResult: ""
    property string calcError: ""

    // ──── Emoji data ────
    property var emojiResults: Services.LauncherService.emojiResults
    property var allEmojis: []
    property bool emojisLoaded: false

    // ──── Script data ────
    property var scriptList: Services.LauncherService.scriptList
    property bool scriptsLoaded: Services.LauncherService.scriptsLoaded

    // ──── Layout ────
    property bool gridMode: false

    IpcHandler {
        target: "launcher"
        function toggle() { launcher.visible = !launcher.visible; }
        function open() { launcher.visible = true; }
        function close() { launcher.visible = false; }
    }

    Timer {
        id: searchDebounceTimer
        interval: 150
        repeat: false
        onTriggered: {
            if (launcher.currentMode === "emoji" && launcher.modeQuery.length > 0) {
                Services.LauncherService.searchEmoji(launcher.modeQuery);
            }
        }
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
                            if (launcher.currentMode === "calc") return Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, Theme.Theme.overlayOpacity);
                            return "transparent";
                        }
                        clip: true
                        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                        Text {
                            id: modeBadgeText
                            anchors.centerIn: parent
                            text: {
                                if (launcher.currentMode === "emoji") return "😀 Emoji";
                                if (launcher.currentMode === "web") return "🌐 Web";
                                if (launcher.currentMode === "scripts") return "⚡ Scripts";
                                if (launcher.currentMode === "calc") return " Calculator";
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
                            if (launcher.currentMode === "apps") {
                                if (text === "e " || text.startsWith("e ")) {
                                    launcher.currentMode = "emoji";
                                    text = text.substring(2);
                                    return;
                                } else if (text === "web " || text.startsWith("web ")) {
                                    launcher.currentMode = "web";
                                    text = text.substring(4);
                                    return;
                                } else if (text === "> " || text.startsWith("> ")) {
                                    launcher.currentMode = "scripts";
                                    text = text.substring(2);
                                    return;
                                } else if (text === "= " || text.startsWith("= ")) {
                                    launcher.currentMode = "calc";
                                    text = text.substring(2);
                                    return;
                                }
                            }

                            launcher._resetIndex();
                            if (launcher.currentMode === "emoji" && launcher.modeQuery.length > 0) {
                                searchDebounceTimer.restart();
                            } else if (launcher.currentMode === "calc") {
                                if (launcher.modeQuery.trim().length === 0) {
                                    launcher.calcResult = "";
                                    launcher.calcError = "";
                                } else {
                                    try {
                                        var res = eval(launcher.modeQuery);
                                        if (res !== undefined) {
                                            launcher.calcResult = res.toString();
                                            launcher.calcError = "";
                                        }
                                    } catch (e) {
                                        launcher.calcResult = "";
                                        launcher.calcError = e.message;
                                    }
                                }
                            }
                        }

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Backspace && searchInput.text.length === 0 && launcher.currentMode !== "apps") {
                                launcher.currentMode = "apps";
                                event.accepted = true;
                            } else if (event.key === Qt.Key_Escape) {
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
                            } else if (event.key === Qt.Key_Tab && launcher.currentMode === "apps") {
                                if (searchInput.text === "e") { launcher.currentMode = "emoji"; searchInput.text = ""; event.accepted = true; }
                                else if (searchInput.text === "w" || searchInput.text === "we" || searchInput.text === "web") { launcher.currentMode = "web"; searchInput.text = ""; event.accepted = true; }
                                else if (searchInput.text === ">") { launcher.currentMode = "scripts"; searchInput.text = ""; event.accepted = true; }
                                else if (searchInput.text === "=") { launcher.currentMode = "calc"; searchInput.text = ""; event.accepted = true; }
                            }
                        }

                        Text {
                            visible: searchInput.text.length === 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Search..."
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeLarge
                            leftPadding: 8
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
                height: parent.height - Theme.Theme.launcherSearchHeight - Theme.Theme.buttonHeight - (Theme.Theme.spacingLarge * 2)

                // ──── List View ────
                ListView {
                    id: resultListView
                    visible: opacity > 0
                    opacity: !launcher.gridMode ? 1.0 : 0.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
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
                    visible: opacity > 0
                    opacity: launcher.gridMode ? 1.0 : 0.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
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
                                        asynchronous: true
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
                        if (launcher.currentMode === "calc") return launcher.calcError !== "" ? launcher.calcError : "Enter a math expression...";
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

            // ──── Footer hints ────
            Item {
                id: footer
                width: parent.width
                height: Theme.Theme.buttonHeight

                Row {
                    anchors.centerIn: parent
                    spacing: Theme.Theme.spacingLarge * 2

                    Repeater {
                        model: [
                            { keys: "e", label: "Emoji" },
                            { keys: "web", label: "Search" },
                            { keys: ">", label: "Scripts" },
                            { keys: "=", label: "Calculator" }
                        ]

                        Column {
                            spacing: -2
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.keys
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                font.bold: true
                                opacity: 0.7
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.label
                                color: Theme.Theme.textMuted
                                font.pixelSize: 10
                                opacity: 0.5
                            }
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
        if (currentMode === "calc" && calcResult !== "") return ["calc"];
        if (currentMode === "calc") return [];
        return _filteredApps();
    }

    function _filteredApps() {
        var apps = DesktopEntries.applications.values;
        var seen = {};
        var filtered = [];
        var search = modeQuery.toLowerCase();

        for (var i = 0; i < apps.length; i++) {
            var app = apps[i];
            var id = app.desktopId || app.name;
            if (seen[id]) continue;

            var name = (app.name || "").toLowerCase();
            var desc = (app.genericName || "").toLowerCase();

            if (modeQuery.length === 0 || name.includes(search) || desc.includes(search)) {
                seen[id] = true;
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
        if (currentMode === "calc") return calcResult;
        return modelData.name || "";
    }

    function _delegateSubtitle(modelData) {
        if (currentMode === "emoji") return "";
        if (currentMode === "scripts") return "~/.local/bin/" + modelData;
        if (currentMode === "calc") return "Press Enter to copy result";
        return modelData.genericName || "";
    }

    function _delegateIcon(modelData) {
        if (currentMode === "emoji") return modelData.e || "";
        if (currentMode === "scripts") return "⚡";
        if (currentMode === "calc") return "🖩";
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
            else resultGridView.currentIndex = next % Math.max(1, cols); // wrap to top of same column ideally
        } else {
            if (resultListView.currentIndex >= resultListView.count - 1) resultListView.currentIndex = 0;
            else resultListView.incrementCurrentIndex();
        }
    }

    function _navUp() {
        if (gridMode) {
            var cols = Math.max(1, Math.floor(resultGridView.width / resultGridView.cellWidth));
            var next = resultGridView.currentIndex - cols;
            if (next >= 0) resultGridView.currentIndex = next;
            else {
                // simple wrap to bottom
                var currCol = resultGridView.currentIndex % cols;
                var totalRows = Math.ceil(resultGridView.count / cols);
                var potentialBottom = ((totalRows - 1) * cols) + currCol;
                if (potentialBottom >= resultGridView.count) potentialBottom -= cols;
                resultGridView.currentIndex = Math.max(0, potentialBottom);
            }
        } else {
            if (resultListView.currentIndex <= 0) resultListView.currentIndex = resultListView.count - 1;
            else resultListView.decrementCurrentIndex();
        }
    }

    function _navRight() {
        if (resultGridView.currentIndex < resultGridView.count - 1) resultGridView.currentIndex++;
        else resultGridView.currentIndex = 0;
    }

    function _navLeft() {
        if (resultGridView.currentIndex > 0) resultGridView.currentIndex--;
        else resultGridView.currentIndex = resultGridView.count - 1;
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
            Services.LauncherService.copyEmoji(modelData.e);
            launcher.visible = false;
            searchInput.text = "";
        } else if (currentMode === "calc") {
            // Copy math result
            Services.LauncherService.copyEmoji(launcher.calcResult);
            launcher.visible = false;
            searchInput.text = "";
        } else if (currentMode === "scripts") {
            Services.LauncherService.runScript(modelData);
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
        Services.LauncherService.searchWeb(query);
        launcher.visible = false;
        searchInput.text = "";
    }

    // ──── Lifecycle ────

    onVisibleChanged: {
        if (visible) {
            launcher.currentMode = "apps";
            searchInput.text = "";
            searchInput.forceActiveFocus();
            resultListView.currentIndex = 0;

            // Load scripts list
            Services.LauncherService.loadScripts();
        }
    }
}
