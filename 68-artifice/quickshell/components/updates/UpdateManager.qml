import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../" as Root

PanelWindow {
    Root.Theme { id: theme }

    id: updateManager
    
    visible: false
    
    property var updates: []
    
    property var lastCheckTime: new Date()
    property string timeSinceCheck: "Just now"
    
    function updateTimeSinceCheck() {
        var now = new Date();
        var diff = Math.floor((now - lastCheckTime) / 1000); // seconds
        
        if (diff < 60) {
            timeSinceCheck = "Just now";
        } else if (diff < 3600) {
            var mins = Math.floor(diff / 60);
            timeSinceCheck = mins + (mins === 1 ? " minute ago" : " minutes ago");
        } else {
            var hours = Math.floor(diff / 3600);
            timeSinceCheck = hours + (hours === 1 ? " hour ago" : " hours ago");
        }
    }
    
    Timer {
        interval: 60000 // Update every minute
        running: updateManager.visible
        repeat: true
        onTriggered: updateTimeSinceCheck()
    }
    
    onLastCheckTimeChanged: updateTimeSinceCheck()
    onVisibleChanged: if(visible) updateTimeSinceCheck()

    // Internal model to handle selection state
    ListModel {
        id: updateModel
    }
    
    property string scriptPath: Qt.resolvedUrl("../../scripts/update_checker.py").toString().replace("file://", "")
    
    signal updateFinished()

    Process {
        id: executeUpdate
        stdout: SplitParser { onRead: data => console.log("Update stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("Update stderr:", data) }
        
        onRunningChanged: {
            if (!running) {
                console.log("Update command finished");
                updateManager.updateFinished();
            }
        }
    }
    
    onUpdatesChanged: {
        updateModel.clear();
        for (var i = 0; i < updates.length; i++) {
            var item = updates[i];
            updateModel.append({
                "name": item.name,
                "old_ver": item.old_ver,
                "new_ver": item.new_ver,
                "repo": item.repo,
                "selected": false // Default to unselected
            });
        }
    }
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-update-manager"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Close on click outside or escape
    MouseArea {
        anchors.fill: parent
        onPressed: updateManager.visible = false
    }
    
    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingSmall
        y: theme.spacingSmall
        
        // Match size with other popups
        width: theme.popupWidth
        height: theme.popupHeight
        
        color: theme.popupBackground
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                updateManager.visible = false;
            }
        }
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }
        
        // Hack to force binding update
        property int _selectionKey: 0

        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingMedium
            spacing: theme.spacingMedium
            
            // Header
            Text {
                text: "Available Updates (" + updateManager.updates.length + ")"
                color: theme.text
                font.pixelSize: 24
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            Text {
                text: "Last checked: " + updateManager.timeSinceCheck
                color: theme.textMuted
                font.pixelSize: theme.fontSizeSmall
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            // List
            ListView {
                id: updateList
                width: parent.width
                height: parent.height - y - theme.buttonHeight - theme.spacingMedium * 2
                clip: true
                spacing: theme.spacingSmall
                
                model: updateModel
                
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 50
                    color: delegateMouseArea.containsMouse ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusMedium
                    
                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            model.selected = !model.selected
                            centerRect._selectionKey++
                        }
                    }
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: theme.spacingSmall
                        spacing: theme.spacingMedium
                        
                        // Checkbox
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: 4
                            color: "transparent"
                            border.color: model.selected ? theme.primary : theme.textMuted
                            border.width: 1
                            
                            Rectangle {
                                anchors.centerIn: parent
                                width: 12
                                height: 12
                                radius: 2
                                color: theme.primary
                                visible: model.selected
                            }
                        }
                        
                        // Package Icon
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰏗"
                            color: theme.primary
                            font.pixelSize: 20
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 40 - 20 - theme.spacingMedium
                            
                            Text {
                                text: model.name || ""
                                color: theme.text
                                font.pixelSize: theme.fontSizeNormal
                                font.bold: true
                            }
                            
                            Text {
                                text: (model.old_ver || "") + " -> " + (model.new_ver || "")
                                color: theme.textMuted
                                font.pixelSize: theme.fontSizeSmall
                            }
                        }
                    }
                }
                
                Text {
                    visible: updateList.count === 0
                    anchors.centerIn: parent
                    text: "System is up to date"
                    color: theme.textMuted
                    font.pixelSize: 18
                }
            }
            

            // Update Button
            Rectangle {
                width: parent.width
                height: theme.buttonHeight
                
                property int selectedCount: {
                    var _ = centerRect._selectionKey; // Force update
                    var count = 0;
                    for(var i = 0; i < updateModel.count; i++) {
                        if(updateModel.get(i).selected) count++;
                    }
                    return count;
                }
                
                property bool hasUpdates: updateModel.count > 0
                
                color: hasUpdates ? theme.primary : theme.surfaceVariant
                radius: theme.radiusMedium
                
                Text {
                    anchors.centerIn: parent
                    text: !parent.hasUpdates ? "No Updates Available" :
                          (parent.selectedCount > 0 ? "Update Selected (" + parent.selectedCount + ")" : "Update All")
                    color: parent.hasUpdates ? theme.primaryText : theme.textMuted
                    font.bold: true
                }
                
                MouseArea {
                    anchors.fill: parent
                    enabled: parent.hasUpdates
                    cursorShape: parent.hasUpdates ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        var args = ["python3", updateManager.scriptPath, "update"];
                        var mode = parent.selectedCount > 0 ? "selected" : "all";
                        
                        if (mode === "selected") {
                            // Collect selected items
                            var selectedItems = [];
                            for(var i = 0; i < updateModel.count; i++) {
                                if(updateModel.get(i).selected) {
                                    args.push(updateModel.get(i).name);
                                }
                            }
                        }
                        
                        console.log("Running update command:", args.join(" "));
                        executeUpdate.command = args;
                        executeUpdate.running = true;
                        updateManager.visible = false; // Close popup
                    }
                }
            }
        }
    }
}
