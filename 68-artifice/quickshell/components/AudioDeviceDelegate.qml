import QtQuick
import Quickshell
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: delegate
    width: parent ? parent.width : 300
    height: 60
    color: theme.surface
    radius: theme.radiusMedium
    
    property string icon: ""
    property string deviceName: ""
    property int volume: 0
    property bool muted: false
    property bool isDefault: false
    property int sinkId: -1 // For streams, which sink they are on
    
    // Internal state for smooth dragging
    property int displayVolume: volume
    property bool dragging: false
    
    onVolumeChanged: {
        if (!dragging) displayVolume = volume
    }
    
    signal volumeSet(int vol)
    signal muteToggled()
    signal setDefault()
    signal moveStream(int mouseX, int mouseY) // Request to move to next sink
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()
    
    // Highlight default device
    border.color: delegate.isDefault ? theme.primary : "transparent"
    function getOverdriveColor(level) {
        if (level <= 0) return theme.primary;
        // Peach/Orange: #fab387 (distinct from red/muted)
        var baseColor = "#fab387";
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2); // Making it lighter/brighter instead of darker?
        // User suggested "darker and darker or lighter and lighter". 
        // Lighter/brighter might feel more like "intensity". 
        // Let's stick with darker as it's often used for "depth" but maybe #fab387 darker is good.
    }
    
    // Adjusted level for logic: only > 100% is level 1+
    property int overdriveLevel: Math.max(0, Math.floor((displayVolume - 1) / 100))

    Row {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 15
        
        // Icon / Mute Button
        Rectangle {
            width: 32
            height: 32
            radius: 8
            color: mouseAreaMute.containsMouse ? theme.surfaceVariant : "transparent"
            anchors.verticalCenter: parent.verticalCenter
            
            Text {
                anchors.centerIn: parent
                text: delegate.muted ? "󰝟" : (delegate.icon || "󰕾")
                color: delegate.muted ? theme.textMuted : delegate.getOverdriveColor(delegate.overdriveLevel)
                font.pixelSize: 20
                font.bold: true
                
                Behavior on color { ColorAnimation { duration: 150 } }
            }
            
            MouseArea {
                id: mouseAreaMute
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: delegate.muteToggled()
            }
        }
        
        Column {
            anchors.verticalCenter: parent.verticalCenter
            // Reserve space for action button (30px + 15px spacing) if visible (!isDefault)
            width: parent.width - 32 - 15 - (!delegate.isDefault ? 45 : 0)
            spacing: 5
            
            Row {
                width: parent.width
                spacing: 5
                
                Text {
                    text: delegate.deviceName
                    color: theme.text
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width - (delegate.isDefault ? 60 : 0)
                }
                
                // Default Label
                Rectangle {
                    visible: delegate.isDefault
                    width: 50
                    height: 14
                    color: theme.primary
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Default"
                        color: theme.background
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
            }
            
            // Slider Container (Larger Hit Area)
            Item {
                width: parent.width
                height: 20 // Hit area height
                
                // Track
                Rectangle {
                    id: sliderTrack
                    width: parent.width
                    height: 4
                    color: theme.surfaceVariant
                    radius: 2
                    anchors.centerIn: parent
                    clip: true
                    
                    // Base Bar (representing previous 100% cycle)
                    Rectangle {
                        visible: delegate.displayVolume > 100
                        width: parent.width
                        height: parent.height
                        color: delegate.getOverdriveColor(delegate.overdriveLevel - 1)
                        radius: 2
                    }
                    
                    // Progress Bar (current cycle)
                    Rectangle {
                        width: {
                            if (delegate.displayVolume <= 0) return 0;
                            var p = ((delegate.displayVolume - 1) % 100) + 1; // 1-100
                            return parent.width * (p / 100);
                        }
                        height: parent.height
                        color: delegate.muted ? theme.textMuted : delegate.getOverdriveColor(delegate.overdriveLevel)
                        radius: 2
                    }
                }
                
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    
                    onPressed: delegate.dragging = true
                    onReleased: delegate.dragging = false
                    onCanceled: delegate.dragging = false
                    
                    function updateVol(mouse) {
                        // Click/Drag limits to 100% (or 150%?)
                        // "Standard" UI usually drags to 100%. Overdrive via scroll or special action?
                        // User said "I can make the audio go past 100 by scrolling".
                        // Use scroll for overdrive. Keep drag at 100 max for safety/standard behavior?
                        // Let's keep drag to 100% for now to avoid accidental blasting.
                        var percent = Math.max(0, Math.min(1, mouse.x / width));
                        var newVol = Math.round(percent * 100);
                        delegate.displayVolume = newVol;
                        delegate.volumeSet(newVol);
                    }
                    
                    onPositionChanged: (mouse) => {
                        if (pressed) updateVol(mouse);
                    }
                    
                    onClicked: (mouse) => updateVol(mouse)
                    
                    onWheel: (wheel) => {
                        var delta = wheel.angleDelta.y > 0 ? 5 : -5;
                        var newVol = delegate.displayVolume + delta;
                        newVol = Math.max(0, Math.min(1000, newVol)); // Cap at 1000%
                        delegate.displayVolume = newVol;
                        delegate.volumeSet(newVol);
                    }
                }
            }
        }
        
        // Context Action Button (Set Default or Move Stream)
        // Hidden if already default
        Rectangle {
            visible: !delegate.isDefault
            width: 30
            height: 30
            radius: 8
            color: mouseAreaAction.containsMouse ? theme.surfaceVariant : "transparent"
            anchors.verticalCenter: parent.verticalCenter
            
            Text {
                anchors.centerIn: parent
                // Icon: 'Check' for set default, 'Swap' for move stream
                text: delegate.sinkId >= 0 ? "󰇙" : "󰄲" 
                color: theme.textSecondary
                font.pixelSize: 18
            }
            
            MouseArea {
                id: mouseAreaAction
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                
                onEntered: {
                    var tooltipText = delegate.sinkId >= 0 ? "Switch Output" : "Set Default";
                    // Map local coordinates to global/parent.
                    // We'll pass the center of the button relative to the delegate to make mapping easier upstream,
                    // or just use mapToItem(null, ...) again.
                    var globalPos = mouseAreaAction.mapToItem(null, mouseAreaAction.width/2, 0);
                    delegate.requestTooltip(tooltipText, globalPos.x, globalPos.y);
                }
                
                onExited: delegate.hideTooltip()
                
                onClicked: (mouse) => {
                    delegate.hideTooltip(); // Hide on click
                    if (delegate.sinkId >= 0) {
                        delegate.moveStream(mouseAreaAction.mapToItem(null, mouse.x, mouse.y).x, mouseAreaAction.mapToItem(null, mouse.x, mouse.y).y);
                    } else {
                        delegate.setDefault();
                    }
                }
            }
        }
    }
}
