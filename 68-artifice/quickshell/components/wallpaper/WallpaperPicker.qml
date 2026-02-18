import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../" as Root

PanelWindow {
    id: wallpaperPicker
    
    signal wallpaperSelected(string path)

    Root.Theme { id: theme }
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-wallpaper-picker"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Background with blur/color
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: theme.spacingSmall
        
        width: 600
        height: 500
        color: theme.background
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            spacing: theme.spacingMedium
            
            Text {
                text: "Select Wallpaper"
                font.pixelSize: theme.fontSizeLarge
                font.bold: true
                color: theme.text
                Layout.alignment: Qt.AlignHCenter
            }
            
            GridView {
                id: wallpaperGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: theme.wallpaperGridSize
                cellHeight: theme.wallpaperGridSize
                
                model: ListModel { id: wallpaperModel }
                
                delegate: Item {
                    width: wallpaperGrid.cellWidth
                    height: wallpaperGrid.cellHeight
                    
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: theme.spacingSmall
                        color: "transparent"
                        border.color: hoverHandler.hovered ? theme.primary : "transparent"
                        border.width: 2
                        radius: theme.radiusMedium
                        
                        HoverHandler { id: hoverHandler }
                        
                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: "file://" + modelData
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 200
                            sourceSize.height: 200
                            
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    setWallpaperProcess.command = ["python3", Qt.resolvedUrl("../../scripts/wallpaper_manager.py").toString().replace("file://", ""), "set", modelData];
                                    setWallpaperProcess.running = true;
                                    wallpaperPicker.wallpaperSelected(modelData);
                                    wallpaperPicker.visible = false;
                                }
                            }
                        }
                    }
                }
            }
            
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: theme.spacingMedium
                
                Button {
                    text: "Refresh"
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 40
                    
                    onClicked: {
                        console.log("Manual refresh requested");
                        refreshTimer.restart();
                    }
                    
                    background: Rectangle {
                        implicitWidth: 100
                        implicitHeight: 40
                        color: parent.down ? theme.surfaceVariant : theme.surface
                        radius: theme.radiusMedium
                    }
                    contentItem: Text {
                        text: parent.text
                        color: theme.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                
                Button {
                    text: "Close"
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 40
                    
                    onClicked: wallpaperPicker.visible = false
                    
                    background: Rectangle {
                        implicitWidth: 100
                        implicitHeight: 40
                        color: parent.down ? theme.surfaceVariant : theme.surface
                        radius: theme.radiusMedium
                    }
                    contentItem: Text {
                        text: parent.text
                        color: theme.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
    
    Process {
        id: listProcess
        command: ["python3", Qt.resolvedUrl("../../scripts/wallpaper_manager.py").toString().replace("file://", ""), "list"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var items = JSON.parse(data);
                    console.log("Loaded " + items.length + " wallpapers");
                    wallpaperModel.clear();
                    items.forEach(item => wallpaperModel.append({modelData: item}));
                } catch(e) {
                    console.log("Error parsing wallpaper list:", e);
                }
            }
        }
        onExited: (code, status) => {
            console.log("Wallpaper list process exited with code:", code);
        }
    }
    
    Process {
        id: setWallpaperProcess
    }
    
    Timer {
        id: refreshTimer
        interval: 100
        repeat: false
        onTriggered: {
            console.log("Refresh timer triggered, running process...");
            wallpaperModel.clear(); // Visual feedback
            listProcess.running = false;
            listProcess.running = true;
        }
    }
    
    onVisibleChanged: {
        if (visible) {
            console.log("WallpaperPicker visible, scheduling refresh...");
            refreshTimer.restart();
            wallpaperGrid.forceActiveFocus();
        }
    }
}
