import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: volumeOSD
    
    property int volume: 0
    property bool muted: false
    
    property bool internalReady: false
    visible: false
    
    // Prevent flash on startup
    Timer {
        interval: 1000
        running: true
        onTriggered: internalReady = true
    }
    
    // Auto-hide after 2 seconds
    Timer {
        id: hideTimer
        interval: 2000
        repeat: false
        onTriggered: visible = false
    }
    
    onVolumeChanged: {
        if (internalReady) {
            visible = true
            hideTimer.restart()
        }
    }
    
    onMutedChanged: {
        if (internalReady) {
            visible = true
            hideTimer.restart()
        }
    }
    
    /* Position: Bottom Center */
    anchors {
        bottom: true
        left: true
        right: true
    }
    
    height: 140 // 40px content + 100px offset
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-volume-osd"
    WlrLayershell.exclusiveZone: -1
    
    color: "transparent"
    
    Rectangle {
        width: 200
        height: 40
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        
        color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.9)
        radius: theme.radiusMedium
        border.color: theme.border
        border.width: theme.borderWidth
        
        Row {
            anchors.centerIn: parent
            spacing: theme.spacingMedium
            
            // Icon
            Text {
                text: {
                    if (volumeOSD.muted) return "󰝟";
                    if (volumeOSD.volume >= 50) return "󰕾";
                    if (volumeOSD.volume >= 25) return "󰖀";
                    return "󰕿";
                }
                color: volumeOSD.muted ? theme.textMuted : theme.text
                font.pixelSize: theme.fontSizeLarge
                verticalAlignment: Text.AlignVCenter
            }
            
            // Bar Background
            Rectangle {
                width: 120
                height: 6
                color: theme.surfaceVariant
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                
                // Fill
                Rectangle {
                    width: parent.width * (volumeOSD.volume / 100)
                    height: parent.height
                    color: volumeOSD.muted ? theme.textMuted : theme.primary
                    radius: 3
                    
                    Behavior on width {
                        NumberAnimation { duration: 100 }
                    }
                }
            }
            
            // Text Percentage
            Text {
                text: volumeOSD.volume + "%"
                color: theme.text
                font.pixelSize: theme.fontSizeNormal
                verticalAlignment: Text.AlignVCenter
                width: 30
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
