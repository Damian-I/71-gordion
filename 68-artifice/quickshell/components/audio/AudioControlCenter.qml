import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../" as Root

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
    
    // Script Paths
    property string managerPath: Qt.resolvedUrl("../../scripts/audio_manager.py").toString().replace("file://", "")
    property string settingsPath: Qt.resolvedUrl("../../scripts/audio_settings.py").toString().replace("file://", "")
    
    property var hiddenDevices: []
    property bool showHiddenOutputs: false
    property bool showHiddenInputs: false
    property bool showHiddenMixer: false
    
    Process {
        id: settingsProcess
        function load() {
            command = ["python3", settingsPath];
            running = true;
        }
        function hide(name) {
            command = ["python3", settingsPath, "hide", name];
            running = true;
        }
        function unhide(name) {
            command = ["python3", settingsPath, "unhide", name];
            running = true;
        }
        
        stdout: SplitParser {
            onRead: data => {
                try {
                    var s = JSON.parse(data);
                    audioControlCenter.hiddenDevices = s.hidden || [];
                } catch(e) {}
            }
        }
    }
    
    Component.onCompleted: settingsProcess.load()
    
    Process {
        id: audioMonitor
        command: ["python3", managerPath, "loop"]
        running: true
        
        stdout: SplitParser {
            onRead: data => {
                try {
                    var state = JSON.parse(data);
                    updateModel(sinkModel, state.sinks, audioControlCenter.showHiddenOutputs);
                    updateModel(sourceModel, state.sources, audioControlCenter.showHiddenInputs);
                    updateModel(streamModel, state.streams, audioControlCenter.showHiddenMixer);
                } catch(e) {
                    console.log("Audio parse error: " + e);
                }
            }
        }
    }
    
    Process {
        id: audioControl
    }
    
    function updateModel(model, newData, showHidden) {
        if (!newData) return;
        
        // 1. Sort: Default device at the top
        newData.sort((a, b) => {
            var aDef = a.isDefault || false;
            var bDef = b.isDefault || false;
            if (aDef && !bDef) return -1;
            if (!aDef && bDef) return 1;
            return 0;
        });
        
        // 2. Filter: Skip hidden unless showHidden is true
        var filteredData = [];
        var processedIds = {};
        for (var i = 0; i < newData.length; i++) {
            var item = newData[i];
            var isHidden = audioControlCenter.hiddenDevices.indexOf(item.raw_name || item.name) !== -1;
            item.isHidden = isHidden; // Add flag for delegate styling
            
            if (!isHidden || showHidden) {
                filteredData.push(item);
                processedIds[item.id] = true;
            }
        }
        
        // 3. Update Model
        for (var i = 0; i < filteredData.length; i++) {
            var item = filteredData[i];
            var id = item.id;
            
            // Find current position of this item
            var foundIdx = -1;
            for (var j = i; j < model.count; j++) { // Optimization: start from i
                if (model.get(j).id === id) {
                    foundIdx = j;
                    break;
                }
            }
            // If not found above i, check below i (unlikely but safe)
            if (foundIdx === -1) {
                for (var j = 0; j < i; j++) {
                    if (model.get(j).id === id) {
                        foundIdx = j;
                        break;
                    }
                }
            }
            
            if (foundIdx !== -1) {
                model.set(foundIdx, item);
                if (foundIdx !== i) {
                    model.move(foundIdx, i, 1);
                }
            } else {
                model.insert(i, item);
            }
        }
        
        // 4. Remove items that aren't in filteredData
        // Go backwards to avoid index shift issues
        for (var i = model.count - 1; i >= 0; i--) {
            var itemId = model.get(i).id;
            if (!processedIds.hasOwnProperty(itemId)) {
                model.remove(i);
            }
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
    
    function hideDevice(name) {
        settingsProcess.hide(name);
    }
    
    function unhideDevice(name) {
        settingsProcess.unhide(name);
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
        
        width: theme.panelWidth
        height: theme.panelHeight
        
        color: theme.panelBackground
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
                    font.pixelSize: theme.fontSizeHeader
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
                    showHidden: audioControlCenter.showHiddenOutputs
                    onToggleShowHidden: audioControlCenter.showHiddenOutputs = !audioControlCenter.showHiddenOutputs
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    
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
                    expanded: true
                    limitHeight: false
                    showHidden: audioControlCenter.showHiddenInputs
                    onToggleShowHidden: audioControlCenter.showHiddenInputs = !audioControlCenter.showHiddenInputs
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    
                    onItemVolumeSet: (id, vol) => audioControlCenter.setSourceVolume(id, vol)
                    onItemSetDefault: (name) => audioControlCenter.setDefaultSource(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }
                
                // Mixer Section
                AudioCategory {
                    title: "Mixer"
                    model: streamModel
                    visible: streamModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: audioControlCenter.showHiddenMixer
                    onToggleShowHidden: audioControlCenter.showHiddenMixer = !audioControlCenter.showHiddenMixer
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    
                    onItemVolumeSet: (id, vol) => audioControlCenter.setStreamVolume(id, vol)
                    onItemMoveStream: (id, sinkId, mouseX, mouseY) => audioControlCenter.showMoveMenu(id, sinkId, mouseX, mouseY)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }
            }
            
            // ScrollBar (Basic visual indicator)
            Rectangle {
                visible: contentFlickable.contentHeight > contentFlickable.height
                width: 4
                height: Math.max(20, contentFlickable.visibleArea.heightRatio * contentFlickable.height)
                y: contentFlickable.visibleArea.yPosition * contentFlickable.height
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
