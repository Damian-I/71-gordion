import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../" as Root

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
    
    implicitHeight: 140 // 40px content + 100px offset
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-volume-osd"
    WlrLayershell.exclusiveZone: -1
    
    color: "transparent"
    
    function getOverdriveColor(level) {
        if (level <= 0) return theme.primary;
        var baseColor = "#fab387"; // Peach/Orange
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }
    
    property int overdriveLevel: Math.max(0, Math.floor((volumeOSD.volume - 1) / 100))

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
                color: volumeOSD.muted ? theme.textMuted : volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel)
                font.pixelSize: theme.fontSizeLarge
                verticalAlignment: Text.AlignVCenter
                
                Behavior on color { ColorAnimation { duration: 150 } }
            }
            
            // Bar Background
            Rectangle {
                id: barTrack
                width: 120
                height: 6
                color: theme.surfaceVariant
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                
                // Base Bar (representing previous 100% cycle)
                Rectangle {
                    visible: volumeOSD.volume > 100
                    width: parent.width
                    height: parent.height
                    color: volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel - 1)
                    radius: 3
                }

                // Progress Bar (current cycle)
                Rectangle {
                    width: {
                        if (volumeOSD.volume <= 0) return 0;
                        var p = ((volumeOSD.volume - 1) % 100) + 1;
                        return parent.width * (p / 100);
                    }
                    height: parent.height
                    color: volumeOSD.muted ? theme.textMuted : volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel)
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
