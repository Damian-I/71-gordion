import QtQuick
import Quickshell
import qs.theme as Theme

Item {
    id: slider
    width: parent.width
    height: 20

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
        if (level <= 0) return Theme.Theme.primary;
        var baseColor = Theme.Theme.audioAccent;
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }

    Rectangle {
        id: sliderTrack
        width: parent.width
        height: 4
        color: Theme.Theme.surfaceVariant
        radius: Theme.Theme.radiusTiny
        anchors.centerIn: parent
        clip: true

        Rectangle {
            visible: slider.displayVolume > 100
            width: parent.width
            height: parent.height
            color: slider.getOverdriveColor(slider.overdriveLevel - 1)
            radius: Theme.Theme.radiusTiny
        }

        Rectangle {
            width: {
                if (slider.displayVolume <= 0) return 0;
                var p = ((slider.displayVolume - 1) % 100) + 1;
                return parent.width * (p / 100);
            }
            height: parent.height
            color: slider.muted ? Theme.Theme.textMuted : slider.getOverdriveColor(slider.overdriveLevel)
            radius: Theme.Theme.radiusTiny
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
            newVol = Math.max(0, Math.min(1000, newVol));
            slider.displayVolume = newVol;
            slider.moved(newVol);
        }
    }
}
