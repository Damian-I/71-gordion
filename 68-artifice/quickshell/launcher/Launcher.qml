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

    IpcHandler {
        target: "launcher"

        function toggle() {
            launcher.visible = !launcher.visible;
        }
        function open() {
            launcher.visible = true;
        }
        function close() {
            launcher.visible = false;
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

            Rectangle {
                width: parent.width
                height: Theme.Theme.launcherSearchHeight
                color: Theme.Theme.surface
                radius: Theme.Theme.radiusLarge

                TextInput {
                    id: searchInput
                    anchors.fill: parent
                    anchors.margins: Theme.Theme.spacingLarge
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeLarge
                    verticalAlignment: TextInput.AlignVCenter
                    focus: launcher.visible

                    onTextChanged: appListView.currentIndex = 0

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Escape) {
                            launcher.visible = false;
                        } else if (event.key === Qt.Key_Down) {
                            appListView.incrementCurrentIndex();
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Up) {
                            appListView.decrementCurrentIndex();
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Return) {
                            if (appListView.currentItem) {
                                appListView.currentItem.launch();
                            }
                            event.accepted = true;
                        }
                    }

                    Text {
                        visible: parent.text.length === 0
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Search applications..."
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeLarge
                    }
                }
            }

            ListView {
                id: appListView
                width: parent.width
                height: parent.height - Theme.Theme.launcherSearchHeight - Theme.Theme.spacingLarge
                clip: true

                model: {
                    var apps = DesktopEntries.applications;
                    if (searchInput.text.length === 0) return apps;
                    var filtered = [];
                    var search = searchInput.text.toLowerCase();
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

                delegate: Rectangle {
                    required property var modelData
                    required property int index

                    width: appListView.width
                    height: Theme.Theme.launcherItemHeight
                    color: appListView.currentIndex === index ? Theme.Theme.surface : "transparent"
                    radius: Theme.Theme.radiusMedium

                    function launch() {
                        modelData.execute();
                        launcher.visible = false;
                        searchInput.text = "";
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: appListView.currentIndex = index
                        onClicked: parent.launch()
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: Theme.Theme.spacingMedium
                        spacing: Theme.Theme.spacingLarge

                        Image {
                            width: Theme.Theme.appIconSize
                            height: Theme.Theme.appIconSize
                            source: modelData.icon ? Quickshell.iconPath(modelData.icon) : ""
                            sourceSize.width: Theme.Theme.appIconSize
                            sourceSize.height: Theme.Theme.appIconSize

                            Rectangle {
                                visible: parent.status !== Image.Ready
                                anchors.fill: parent
                                color: Theme.Theme.surfaceVariant
                                radius: Theme.Theme.radiusSmall

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.name.charAt(0).toUpperCase()
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.iconFontSize
                                    font.bold: true
                                }
                            }
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                text: modelData.name
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeMedium
                                font.bold: true
                            }

                            Text {
                                text: modelData.genericName || ""
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                visible: text.length > 0
                            }
                        }
                    }
                }
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            searchInput.text = "";
            searchInput.forceActiveFocus();
            appListView.currentIndex = 0;
        }
    }
}
