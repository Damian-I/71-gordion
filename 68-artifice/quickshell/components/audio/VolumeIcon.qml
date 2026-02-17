import QtQuick
import Quickshell.Io
import "../../" as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: volumeIcon
    width: theme.barItemWidth
    height: theme.barItemHeight
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    property int volume: 0
    property bool muted: false
    property var activeScreen
    
    // Periodically check volume (every 2 seconds)
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: volumeCheck.running = true
    }
    
    Component.onCompleted: volumeCheck.running = true
    
    Process {
        id: volumeCheck
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                // Example output: "Volume: 0.45 [MUTED]" or "Volume: 0.45"
                var parts = data.trim().split(" ");
                if (parts.length >= 2 && parts[0] === "Volume:") {
                    var vol = parseFloat(parts[1]);
                    var newVol = Math.round(vol * 100);
                    if (volumeIcon.volume !== newVol) {
                        volumeIcon.volume = newVol;
                    }
                    
                    var isMuted = data.includes("[MUTED]");
                    if (volumeIcon.muted !== isMuted) {
                        volumeIcon.muted = isMuted;
                    }
                }
            }
        }
    }
    
    Process {
        id: volumeControl
        onExited: volumeCheck.running = true // Refresh after change
    }
    
    Text {
        anchors.centerIn: parent
        text: {
            if (volumeIcon.muted) return "󰝟";
            if (volumeIcon.volume >= 50) return "󰕾";
            if (volumeIcon.volume >= 25) return "󰖀";
            if (volumeIcon.volume > 0) return "󰕿";
            return "󰝟";
        }
        color: volumeIcon.muted ? theme.textMuted : theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    // Tooltip for volume percentage
    Rectangle {
        visible: mouseArea.containsMouse
        anchors.bottom: parent.top
        anchors.bottomMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter
        width: volText.width + 10
        height: 20
        color: theme.surface
        radius: theme.radiusSmall
        border.color: theme.border
        border.width: 1
        
        Text {
            id: volText
            anchors.centerIn: parent
            text: volumeIcon.volume + "%"
            color: theme.text
            font.pixelSize: theme.fontSizeSmall
        }
    }
    
    function toggleMute() {
        volumeControl.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        volumeControl.running = true;
    }
    
    signal clicked(var mouse)
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        
        onClicked: (mouse) => volumeIcon.clicked(mouse)
        
        onWheel: (wheel) => {
            if (wheel.angleDelta.y > 0) {
                volumeControl.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%+"];
            } else {
                volumeControl.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"];
            }
            volumeControl.running = true;
        }
    }
    
    VolumeOSD {
        volume: volumeIcon.volume
        muted: volumeIcon.muted
        screen: volumeIcon.activeScreen
    }
}
