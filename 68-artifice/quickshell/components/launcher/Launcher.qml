import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import "../../" as Root

PanelWindow {
    Root.Theme { id: theme }
    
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
    
    color: theme.overlayColor
    
    Timer {
        interval: 50
        running: true
        repeat: true
        onTriggered: {
            toggleCheck.running = true;
        }
    }
    
    Process {
        id: toggleCheck
        command: ["sh", "-c", "if [ -f /tmp/quickshell-launcher-toggle ]; then rm /tmp/quickshell-launcher-toggle; echo toggle; fi"]
        
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() === "toggle") {
                    launcher.visible = !launcher.visible;
                }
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
        width: theme.launcherWidth
        height: theme.launcherHeight
        color: theme.background
        radius: theme.radiusXLarge
        border.color: theme.border
        border.width: theme.borderWidth * 2
        
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.launcherPadding
            spacing: theme.spacingLarge
            
            Rectangle {
                width: parent.width
                height: theme.launcherSearchHeight
                color: theme.surface
                radius: theme.radiusLarge
                
                TextInput {
                    id: searchInput
                    anchors.fill: parent
                    anchors.margins: theme.spacingLarge
                    
                    color: theme.text
                    font.pixelSize: theme.fontSizeLarge
                    verticalAlignment: TextInput.AlignVCenter
                    
                    focus: launcher.visible
                    
                    onTextChanged: {
                        appListView.currentIndex = 0;
                    }
                    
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
                        color: theme.textMuted
                        font.pixelSize: theme.fontSizeLarge
                    }
                }
            }
            
            ListView {
                id: appListView
                width: parent.width
                height: parent.height - theme.launcherSearchHeight - theme.spacingLarge
                clip: true
                
                model: {
                    var apps = DesktopEntries.applications;
                    if (searchInput.text.length === 0) {
                        return apps;
                    }
                    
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
                    height: theme.launcherItemHeight
                    color: appListView.currentIndex === index ? theme.surface : "transparent"
                    radius: theme.radiusMedium
                    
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
                        anchors.margins: theme.spacingMedium
                        spacing: theme.spacingLarge
                        
                        Image {
                            width: theme.appIconSize
                            height: theme.appIconSize
                            source: modelData.icon ? Quickshell.iconPath(modelData.icon) : ""
                            sourceSize.width: theme.appIconSize
                            sourceSize.height: theme.appIconSize
                            
                            Rectangle {
                                visible: parent.status !== Image.Ready
                                anchors.fill: parent
                                color: theme.surfaceVariant
                                radius: theme.radiusSmall
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.name.charAt(0).toUpperCase()
                                    color: theme.text
                                    font.pixelSize: theme.iconFontSize
                                    font.bold: true
                                }
                            }
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            
                            Text {
                                text: modelData.name
                                color: theme.text
                                font.pixelSize: theme.fontSizeMedium
                                font.bold: true
                            }
                            
                            Text {
                                text: modelData.genericName || ""
                                color: theme.textMuted
                                font.pixelSize: theme.fontSizeNormal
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
