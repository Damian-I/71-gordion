import QtQuick
import Quickshell
import "../../" as Root

Item {
    Root.Theme { id: theme }

    id: slider
    width: parent.width
    height: 20 // Hit area height

    property int volume: 0
    property int displayVolume: volume
    property bool muted: false
    property int overdriveLevel: 0
    property bool dragging: false

    signal moved(int vol)

    onVolumeChanged: {
        if (!dragging) displayVolume = volume
    }

    function getOverdriveColor(level) {
        if (level <= 0) return theme.primary;
        var baseColor = "#fab387";
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }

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
            visible: slider.displayVolume > 100
            width: parent.width
            height: parent.height
            color: slider.getOverdriveColor(slider.overdriveLevel - 1)
            radius: 2
        }

        // Progress Bar (current cycle)
        Rectangle {
            width: {
                if (slider.displayVolume <= 0) return 0;
                var p = ((slider.displayVolume - 1) % 100) + 1; // 1-100
                return parent.width * (p / 100);
            }
            height: parent.height
            color: slider.muted ? theme.textMuted : slider.getOverdriveColor(slider.overdriveLevel)
            radius: 2
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onPressed: slider.dragging = true
        onReleased: slider.dragging = false
        onCanceled: slider.dragging = false

        function updateVol(mouse) {
            var percent = Math.max(0, Math.min(1, mouse.x / width));
            var newVol = Math.round(percent * 100);
            slider.displayVolume = newVol;
            slider.moved(newVol);
        }

        onPositionChanged: (mouse) => {
            if (pressed) updateVol(mouse);
        }

        onClicked: (mouse) => updateVol(mouse)

        onWheel: (wheel) => {
            var delta = wheel.angleDelta.y > 0 ? 5 : -5;
            var newVol = slider.displayVolume + delta;
            newVol = Math.max(0, Math.min(1000, newVol)); // Cap at 1000%
            slider.displayVolume = newVol;
            slider.moved(newVol);
        }
    }
}
