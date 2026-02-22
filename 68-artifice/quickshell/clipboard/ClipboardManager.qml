import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Item {
    id: clipboardRoot

    property bool showing: false
    property string activeTab: "Recent"
    property var screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null

    function updateActiveScreen() {
        var focusedMonitor = Hyprland.focusedMonitor;
        if (focusedMonitor) {
            for (var i = 0; i < Quickshell.screens.length; i++) {
                if (Quickshell.screens[i].name === focusedMonitor.name) {
                    clipboardRoot.screen = Quickshell.screens[i];
                    break;
                }
            }
        }
    }

    function toggle() { 
        if (!showing) updateActiveScreen();
        showing = !showing; 
    }
    function open() { 
        updateActiveScreen();
        showing = true; 
    }
    function close() { showing = false; }

    onShowingChanged: {
        backdrop.visible = showing;
        panel.visible = showing;
        if (showing) {
            searchInput.text = "";
            searchInput.forceActiveFocus();
        }
    }

    IpcHandler {
        target: "clipboard"
        function toggle() { clipboardRoot.toggle(); }
        function open() { clipboardRoot.open(); }
        function close() { clipboardRoot.close(); }
    }

    // ──── Backdrop: full-screen transparent click-to-dismiss ────
    PanelWindow {
        id: backdrop
        visible: false
        screen: clipboardRoot.screen

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-clipboard-backdrop"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onPressed: clipboardRoot.showing = false
        }
    }

    // ──── Panel: sized to content, protected from screen share ────
    PanelWindow {
        id: panel
        visible: false
        screen: clipboardRoot.screen

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        WlrLayershell.namespace: "quickshell-clipboard"

        anchors {
            top: true
            right: true
        }

        implicitWidth: Theme.Theme.panelWidth + Theme.Theme.spacingSmall
        implicitHeight: Theme.Theme.panelHeight + Theme.Theme.spacingSmall

        color: "transparent"

        Rectangle {
            id: centerRect
            anchors.right: parent.right
            anchors.rightMargin: Theme.Theme.spacingSmall
            y: Theme.Theme.spacingSmall

            width: Theme.Theme.panelWidth
            height: Theme.Theme.panelHeight

            color: Theme.Theme.panelBackground
            radius: Theme.Theme.radiusLarge
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth

            focus: true
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    clipboardRoot.showing = false;
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            Item {
                anchors.fill: parent
                anchors.margins: Theme.Theme.spacingLarge

                Column {
                    id: header
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: Theme.Theme.spacingSmall

                    Text {
                        text: "Clipboard History"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeHeader
                        font.bold: true
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Row {
                        width: parent.width
                        spacing: Theme.Theme.spacingSmall

                        Rectangle {
                            width: parent.width - (80 + 80 + Theme.Theme.spacingSmall * 2)
                            height: Theme.Theme.inputHeight
                            color: Theme.Theme.surface
                            radius: Theme.Theme.inputRadius
                            border.color: Theme.Theme.border
                            border.width: Theme.Theme.borderWidth

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                anchors.margins: 8
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                verticalAlignment: TextInput.AlignVCenter
                                clip: true

                                Keys.onPressed: event => {
                                    if (event.key === Qt.Key_Down || (event.key === Qt.Key_S && event.modifiers & Qt.ControlModifier)) {
                                        clipboardList.incrementCurrentIndex();
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Up || (event.key === Qt.Key_W && event.modifiers & Qt.ControlModifier)) {
                                        clipboardList.decrementCurrentIndex();
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Tab && event.modifiers & Qt.ControlModifier) {
                                        if (clipboardList.currentItem) clipboardList.currentItem.pinClicked();
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Tab) {
                                        clipboardRoot.activeTab = (clipboardRoot.activeTab === "Recent" ? "Pinned" : "Recent");
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || (event.key === Qt.Key_Space && event.modifiers & Qt.ControlModifier)) {
                                        if (clipboardList.currentItem) clipboardList.currentItem.copyClicked();
                                        event.accepted = true;
                                    } else if (event.key === Qt.Key_Delete || (event.key === Qt.Key_X && event.modifiers & Qt.ControlModifier)) {
                                        if (clipboardList.currentItem) clipboardList.currentItem.deleteClicked();
                                        event.accepted = true;
                                    } else if ((event.key === Qt.Key_P || event.key === Qt.Key_Tab) && event.modifiers & Qt.ControlModifier) {
                                        if (clipboardList.currentItem) clipboardList.currentItem.pinClicked();
                                        event.accepted = true;
                                    }
                                }

                                onTextChanged: clipboardList.currentIndex = 0

                                Text {
                                    text: "Search..."
                                    color: Theme.Theme.textMuted
                                    visible: !parent.text && !parent.activeFocus
                                    anchors.verticalCenter: parent.verticalCenter
                                    leftPadding: 8
                                }
                            }
                        }

                        ClipboardTabButton {
                            label: "Recent"
                            isActive: clipboardRoot.activeTab === "Recent"
                            onClicked: clipboardRoot.activeTab = "Recent"
                        }
                        ClipboardTabButton {
                            label: "Pinned"
                            isActive: clipboardRoot.activeTab === "Pinned"
                            onClicked: clipboardRoot.activeTab = "Pinned"
                        }
                    }
                }

                ListView {
                    id: clipboardList
                    anchors.top: header.bottom
                    anchors.bottom: footer.top
                    anchors.topMargin: Theme.Theme.spacingLarge
                    anchors.bottomMargin: Theme.Theme.spacingLarge
                    anchors.left: parent.left
                    anchors.right: parent.right
                    clip: true
                    spacing: Theme.Theme.spacingMedium
                    highlightFollowsCurrentItem: true
                    currentIndex: 0

                    add: Transition {
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
                        NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 200 }
                    }

                    remove: Transition {
                        NumberAnimation { property: "opacity"; to: 0; duration: 200 }
                        NumberAnimation { property: "scale"; to: 0.9; duration: 200 }
                    }

                    displaced: Transition {
                        NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutQuad }
                    }

                    model: {
                        var all = Services.ClipboardService.clipboardHistory;
                        var filtered = all;

                        if (clipboardRoot.activeTab === "Pinned") {
                            filtered = filtered.filter(item => item.pinned);
                        }

                        if (searchInput.text !== "") {
                            var query = searchInput.text.toLowerCase();
                            filtered = filtered.filter(item =>
                                item.text && item.text.toLowerCase().includes(query)
                            );
                        }

                        return filtered;
                    }

                    delegate: ClipboardItemDelegate {
                        width: ListView.view.width
                        delegateModels: modelData

                        onCopyClicked: {
                            Services.ClipboardService.copyItem(modelData.id);
                            clipboardRoot.showing = false;
                        }
                        onDeleteClicked: Services.ClipboardService.deleteItem(modelData.id)
                        onPinClicked: Services.ClipboardService.pinItem(modelData.id)
                    }

                    Text {
                        visible: clipboardList.count === 0
                        anchors.centerIn: parent
                        text: searchInput.text !== "" ? "No matches found" : "Clipboard empty"
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeLarge
                    }
                }

                Item {
                    id: footer
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: Theme.Theme.buttonHeight + 10

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.Theme.spacingLarge * 1.5

                        Repeater {
                            model: [
                                { keys: "↑↓ · WS", label: "Navigation" },
                                { keys: "Tab", label: "Toggle View" },
                                { keys: "⌃Tab · P", label: "Pin" },
                                { keys: "↵ · ⌃Space", label: "Copy" },
                                { keys: "Del · ⌃X", label: "Delete" }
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

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 100
                        height: Theme.Theme.buttonHeight - 4
                        color: clearMouseArea.containsMouse ? Theme.Theme.error : "transparent"
                        radius: Theme.Theme.radiusMedium
                        border.color: Theme.Theme.error
                        border.width: Theme.Theme.borderWidth
                        visible: clipboardRoot.activeTab === "Recent" && Services.ClipboardService.clipboardHistory.length > 0

                        Text {
                            anchors.centerIn: parent
                            text: "Clear All"
                            color: clearMouseArea.containsMouse ? Theme.Theme.onError : Theme.Theme.error
                            font.bold: true
                            font.pixelSize: Theme.Theme.fontSizeSmall
                        }

                        MouseArea {
                            id: clearMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Services.ClipboardService.clearHistory()
                        }
                    }
                }
            }
        }
    }
}
