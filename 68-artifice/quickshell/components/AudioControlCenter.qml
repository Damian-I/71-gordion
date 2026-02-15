import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: audioControlCenter
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-audio-control"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Close on click outside
    MouseArea {
        anchors.fill: parent
        onPressed: audioControlCenter.visible = false
        z: -1
    }
    
    // Audio State Logic
    ListModel { id: sinkModel }
    ListModel { id: sourceModel }
    ListModel { id: streamModel }
    
    // Script Path
    property string scriptPath: Qt.resolvedUrl("../scripts/audio_manager.py").toString().replace("file://", "")
    
    Process {
        id: audioMonitor
        command: ["python3", scriptPath, "loop"]
        running: true
        
        stdout: SplitParser {
            onRead: data => {
                try {
                    var state = JSON.parse(data);
                    updateModel(sinkModel, state.sinks);
                    updateModel(sourceModel, state.sources);
                    updateModel(streamModel, state.streams);
                } catch(e) {
                    console.log("Audio parse error: " + e);
                }
            }
        }
    }
    
    Process {
        id: audioControl
    }
    
    function updateModel(model, newData) {
        // Create a map of current ID -> index
        var currentMap = {};
        for (var i = 0; i < model.count; i++) {
            currentMap[model.get(i).id] = i;
        }
        
        // Process new data
        for (var i = 0; i < newData.length; i++) {
            var item = newData[i];
            var id = item.id;
            
            if (currentMap.hasOwnProperty(id)) {
                // Update existing
                var idx = currentMap[id];
                model.set(idx, item);
                delete currentMap[id]; // Mark as visited
            } else {
                // Add new
                model.append(item);
            }
        }
        
        // Remove items that were not visited (no longer in new data)
        // We iterate backwards to avoid index shifting issues
        var toRemove = [];
        for (var id in currentMap) {
            toRemove.push(currentMap[id]);
        }
        toRemove.sort((a,b) => b-a); // Sort descending
        
        for (var i = 0; i < toRemove.length; i++) {
            model.remove(toRemove[i]);
        }
    }
    
    function setSinkVolume(id, vol) {
        audioControl.command = ["pactl", "set-sink-volume", id, vol + "%"];
        audioControl.running = true;
    }
    
    function setSourceVolume(id, vol) {
        audioControl.command = ["pactl", "set-source-volume", id, vol + "%"];
        audioControl.running = true;
    }
    
    function setStreamVolume(id, vol) {
        audioControl.command = ["pactl", "set-sink-input-volume", id, vol + "%"];
        audioControl.running = true;
    }
    
    function toggleSinkMute(id) {
        audioControl.command = ["pactl", "set-sink-mute", id, "toggle"];
        audioControl.running = true;
    }

    function setDefaultSink(name) {
        audioControl.command = ["pactl", "set-default-sink", name];
        audioControl.running = true;
    }
    
    function setDefaultSource(name) {
        audioControl.command = ["pactl", "set-default-source", name];
        audioControl.running = true;
    }
    
    function showMoveMenu(streamId, currentSinkId, globalX, globalY) {
        // Map global coordinates to centerRect local coordinates
        var localPos = centerRect.mapFromItem(null, globalX, globalY);
        
        // Align right side of menu with click x, or center? 
        // Let's try to keep it under the mouse.
        // Menu width is 250.
        
        var targetX = localPos.x - 200; // Shift left so mouse is near right edge of menu
        var targetY = localPos.y + 10;  // Slightly below cursor
        
        streamMoveMenu.x = Math.min(Math.max(0, targetX), centerRect.width - 250);
        streamMoveMenu.y = Math.min(Math.max(0, targetY), centerRect.height - streamMoveMenu.height);
        
        streamMoveMenu.targetStreamId = streamId;
        streamMoveMenu.currentSinkId = currentSinkId;
        streamMoveMenu.visible = true;
    }
    
    function moveStreamToSink(streamId, sinkId) {
        audioControl.command = ["pactl", "move-sink-input", streamId, sinkId];
        audioControl.running = true;
    }

    Rectangle {
        id: centerRect
        // Align near the volume icon (right side)
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingSmall
        y: theme.spacingSmall 
        
        width: theme.popupWidth
        height: 600
        
        color: theme.popupBackground
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        // Menu Overlay
        StreamMoveMenu {
            id: streamMoveMenu
            visible: false
            model: sinkModel
            onSinkSelected: (streamId, sinkId) => audioControlCenter.moveStreamToSink(streamId, sinkId)
            onCloseRequested: visible = false
            
            // Close when clicking outside (handled by a MouseArea below it or global)
        }
        
        // Click blocker for menu
        MouseArea {
            anchors.fill: parent
            visible: streamMoveMenu.visible
            z: 99
            onClicked: streamMoveMenu.visible = false
        }
        
        Flickable {
            id: contentFlickable
            anchors.fill: parent
            anchors.margins: 1
            contentHeight: contentColumn.height + theme.spacingLarge * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            
            Column {
                id: contentColumn
                width: parent.width - theme.spacingLarge * 2
                // Center horizontally with margins
                x: theme.spacingLarge
                y: theme.spacingLarge
                spacing: theme.spacingLarge
                
                // Header
                Text {
                    text: "Audio Control"
                    color: theme.text
                    font.pixelSize: 24
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
                
                // Output Section
                AudioCategory {
                    title: "Output"
                    model: sinkModel
                    visible: sinkModel.count > 0
                    expanded: true
                    limitHeight: false
                    onItemVolumeSet: (id, vol) => audioControlCenter.setSinkVolume(id, vol)
                    onItemMuteToggled: (id) => audioControlCenter.toggleSinkMute(id)
                    onItemSetDefault: (name) => audioControlCenter.setDefaultSink(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }
                
                // Input Section
                AudioCategory {
                    title: "Input"
                    model: sourceModel
                    visible: sourceModel.count > 0
                    expanded: false
                    limitHeight: false
                    onItemVolumeSet: (id, vol) => audioControlCenter.setSourceVolume(id, vol)
                    onItemSetDefault: (name) => audioControlCenter.setDefaultSource(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                    // Input mute usually not exposed in basic UI, but can be added if needed
                }
                
                // Mixer Section
                AudioCategory {
                    title: "Mixer"
                    model: streamModel
                    visible: streamModel.count > 0
                    expanded: true
                    limitHeight: false
                    onItemVolumeSet: (id, vol) => audioControlCenter.setStreamVolume(id, vol)
                    onItemMoveStream: (id, sinkId, mouseX, mouseY) => audioControlCenter.showMoveMenu(id, sinkId, mouseX, mouseY)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }
            }
            
            // ScrollBar (Basic visual indicator)
            Rectangle {
                visible: parent.contentHeight > parent.height
                width: 4
                height: Math.max(20, parent.visibleArea.heightRatio * parent.height)
                y: parent.visibleArea.yPosition * parent.height
                color: theme.surfaceVariant
                radius: 2
                anchors.right: parent.right
                anchors.rightMargin: 4
            }
        }
        
        // Shared Tooltip
        Rectangle {
            id: sharedTooltip
            visible: false
            color: theme.text
            height: 24
            width: tooltipText.contentWidth + 16
            radius: 4
            z: 200 // Above everything
            
            property int targetX: 0
            property int targetY: 0
            
            Text {
                id: tooltipText
                anchors.centerIn: parent
                color: theme.background
                font.pixelSize: 12
            }
        }
    }
    
    function showTooltip(text, globalX, globalY) {
        tooltipText.text = text;
        
        // Map global coordinates to local
        var localPos = centerRect.mapFromItem(null, globalX, globalY);
        
        // Position centering horizontally on target
        var tx = localPos.x - sharedTooltip.width / 2;
        
        // Position above by default
        var ty = localPos.y - sharedTooltip.height - 8;
        
        // Smart flip: if not enough space on top, flip to bottom
        if (ty < 0) {
            ty = localPos.y + 20; // 20px gap/height of item approx
        }
        
        // Constrain horizontally
        tx = Math.max(theme.spacingSmall, Math.min(tx, centerRect.width - sharedTooltip.width - theme.spacingSmall));
        
        sharedTooltip.x = tx;
        sharedTooltip.y = ty;
        sharedTooltip.visible = true;
    }
    
    function hideTooltip() {
        sharedTooltip.visible = false;
    }
}
