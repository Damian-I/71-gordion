import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io

PanelWindow {
    id: launcher
    
    visible: false
    
    // Use overlay layer so it appears above everything
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-launcher"
    
    // Fill entire screen but transparent
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "#00000080"  // Semi-transparent black background
    
    // Watch for toggle file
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
    
    // Close on click outside
    MouseArea {
        anchors.fill: parent
        onClicked: launcher.visible = false
    }
    
    // Centered launcher box
    Rectangle {
        id: launcherRect
        anchors.centerIn: parent
        width: 600
        height: 500
        color: "#1e1e2e"
        radius: 12
        border.color: "#313244"
        border.width: 2
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {} // Eat the click
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15
            
            Rectangle {
                width: parent.width
                height: 50
                color: "#313244"
                radius: 8
                
                TextInput {
                    id: searchInput
                    anchors.fill: parent
                    anchors.margins: 15
                    
                    color: "#cdd6f4"
                    font.pixelSize: 16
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
                        color: "#6c7086"
                        font.pixelSize: 16
                    }
                }
            }
            
            ListView {
                id: appListView
                width: parent.width
                height: parent.height - 65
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
                    height: 60
                    color: appListView.currentIndex === index ? "#313244" : "transparent"
                    radius: 6
                    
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
                        anchors.margins: 10
                        spacing: 15
                        
                        Image {
                            width: 40
                            height: 40
                            source: modelData.icon ? Quickshell.iconPath(modelData.icon) : ""
                            sourceSize.width: 40
                            sourceSize.height: 40
                            
                            Rectangle {
                                visible: parent.status !== Image.Ready
                                anchors.fill: parent
                                color: "#45475a"
                                radius: 4
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.name.charAt(0).toUpperCase()
                                    color: "#cdd6f4"
                                    font.pixelSize: 20
                                    font.bold: true
                                }
                            }
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            
                            Text {
                                text: modelData.name
                                color: "#cdd6f4"
                                font.pixelSize: 14
                                font.bold: true
                            }
                            
                            Text {
                                text: modelData.genericName || ""
                                color: "#6c7086"
                                font.pixelSize: 12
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
