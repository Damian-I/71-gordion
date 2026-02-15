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
    border.width: delegate.isDefault ? 2 : 0
    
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
                color: delegate.muted ? theme.textMuted : theme.primary
                font.pixelSize: 20
                font.bold: true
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
                    
                    // Fill
                    Rectangle {
                        width: Math.max(0, Math.min(parent.width, parent.width * (delegate.displayVolume / 100)))
                        height: parent.height
                        color: delegate.muted ? theme.textMuted : theme.primary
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
                        var percent = Math.max(0, Math.min(1, mouse.x / width));
                        var newVol = Math.round(percent * 100);
                        delegate.displayVolume = newVol;
                        delegate.volumeSet(newVol);
                    }
                    
                    onPositionChanged: (mouse) => {
                        if (pressed) updateVol(mouse);
                    }
                    
                    onClicked: (mouse) => updateVol(mouse)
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
