import QtQuick
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: volumeIcon
    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    property var activeScreen

    Text {
        anchors.centerIn: parent
        text: {
            if (Services.AudioService.muted) return "󰝟";
            if (Services.AudioService.volume >= 50) return "󰕾";
            if (Services.AudioService.volume >= 25) return "󰖀";
            if (Services.AudioService.volume > 0) return "󰕿";
            return "󰝟";
        }
        color: Services.AudioService.muted ? Theme.Theme.textMuted : Theme.Theme.text
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    Rectangle {
        visible: mouseArea.containsMouse
        anchors.bottom: parent.top
        anchors.bottomMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter
        width: volText.width + 10
        height: 20
        color: Theme.Theme.surface
        radius: Theme.Theme.radiusSmall
        border.color: Theme.Theme.border
        border.width: 1

        Text {
            id: volText
            anchors.centerIn: parent
            text: Services.AudioService.volume + "%"
            color: Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeSmall
        }
    }

    signal clicked(var mouse)

    function toggleMute() {
        Services.AudioService.toggleMute();
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => volumeIcon.clicked(mouse)
        onWheel: (wheel) => {
            if (wheel.angleDelta.y > 0) {
                Services.AudioService.adjustVolume(5);
            } else {
                Services.AudioService.adjustVolume(-5);
            }
        }
    }

    VolumeOSD {
        volume: Services.AudioService.volume
        muted: Services.AudioService.muted
        screen: volumeIcon.activeScreen
    }
}
