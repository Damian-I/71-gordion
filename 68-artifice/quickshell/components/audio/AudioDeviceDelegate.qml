import QtQuick
import Quickshell
import "../../" as Root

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
    property bool isHidden: false
    
    signal volumeSet(int vol)
    signal muteToggled()
    signal setDefault()
    signal hideRequested()
    signal unhideRequested()
    signal moveStream(int mouseX, int mouseY) // Request to move to next sink
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()
    
    // Dim hidden items
    opacity: delegate.isHidden ? 0.5 : 1.0
    
    // Highlight default device
    border.color: delegate.isDefault ? theme.primary : "transparent"
    border.width: delegate.isDefault ? 2 : 0

    // Adjusted level for logic: only > 100% is level 1+
    property int overdriveLevel: Math.max(0, Math.floor((audioSlider.displayVolume - 1) / 100))

    Row {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 15
        
        // Icon / Mute Button
        AudioMuteButton {
            anchors.verticalCenter: parent.verticalCenter
            muted: delegate.muted
            icon: delegate.icon
            overdriveLevel: delegate.overdriveLevel
            
            onClicked: delegate.muteToggled()
        }
        
        Column {
            anchors.verticalCenter: parent.verticalCenter
            // Reserve space for action buttons (30px/60px + spacing)
            // AudioMuteButton is iconButtonSize (32) + spacing (15) + Actions (approx 70-80)
            width: parent.width - 32 - 15 - (actions.width + 5) 
            spacing: 5
            
            Row {
                width: parent.width
                spacing: 5
                
                Text {
                    id: deviceNameText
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
            AudioSlider {
                id: audioSlider
                volume: delegate.volume
                muted: delegate.muted
                overdriveLevel: delegate.overdriveLevel
                
                onMoved: (vol) => delegate.volumeSet(vol)
            }
        }
        
        // Actions Section
        AudioDeviceActions {
            id: actions
            anchors.verticalCenter: parent.verticalCenter
            
            isHidden: delegate.isHidden
            isDefault: delegate.isDefault
            sinkId: delegate.sinkId
            
            onHideRequested: delegate.hideRequested()
            onUnhideRequested: delegate.unhideRequested()
            onSetDefault: delegate.setDefault()
            onMoveStream: (x, y) => delegate.moveStream(x, y)
            onRequestTooltip: (text, x, y) => delegate.requestTooltip(text, x, y)
            onHideTooltip: delegate.hideTooltip()
        }
    }
}
