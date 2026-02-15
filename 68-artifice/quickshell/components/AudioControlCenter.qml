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
    
    function moveStreamToNextSink(streamId, currentSinkId) {
        // Find current sink index in our model
        var currentIdx = -1;
        var sinkIds = [];
        
        for (var i = 0; i < sinkModel.count; i++) {
            var sId = sinkModel.get(i).id;
            sinkIds.push(sId);
            if (sId == currentSinkId) currentIdx = i;
        }
        
        if (sinkIds.length < 2) return; // Nowhere to move
        
        // Next sink (wrap around)
        var nextIdx = (currentIdx + 1) % sinkIds.length;
        var nextSinkId = sinkIds[nextIdx];
        
        audioControl.command = ["pactl", "move-sink-input", streamId, nextSinkId];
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
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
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
                onItemVolumeSet: (id, vol) => audioControlCenter.setSinkVolume(id, vol)
                onItemMuteToggled: (id) => audioControlCenter.toggleSinkMute(id)
                onItemSetDefault: (name) => audioControlCenter.setDefaultSink(name)
            }
            
            // Input Section
            AudioCategory {
                title: "Input"
                model: sourceModel
                visible: sourceModel.count > 0
                expanded: false
                onItemVolumeSet: (id, vol) => audioControlCenter.setSourceVolume(id, vol)
                onItemSetDefault: (name) => audioControlCenter.setDefaultSource(name)
                // Input mute usually not exposed in basic UI, but can be added if needed
            }
            
            // Mixer Section
            AudioCategory {
                title: "Mixer"
                model: streamModel
                visible: streamModel.count > 0
                expanded: true
                onItemVolumeSet: (id, vol) => audioControlCenter.setStreamVolume(id, vol)
                onItemMoveStream: (id, sinkId) => audioControlCenter.moveStreamToNextSink(id, sinkId)
            }
        }
    }
}
