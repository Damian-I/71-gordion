import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme

PanelWindow {
    id: volumeOSD

    property int volume: 0
    property bool muted: false

    property bool internalReady: false
    visible: false

    Timer {
        interval: 1000
        running: true
        onTriggered: internalReady = true
    }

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

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: 140

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-volume-osd"
    WlrLayershell.exclusiveZone: -1

    color: "transparent"

    function getOverdriveColor(level) {
        if (level <= 0) return Theme.Theme.primary;
        var baseColor = Theme.Theme.audioAccent;
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }

    property int overdriveLevel: Math.max(0, Math.floor((volumeOSD.volume - 1) / 100))

    Rectangle {
        width: 200
        height: 40
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, Theme.Theme.osdOpacity)
        radius: Theme.Theme.radiusMedium
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        Row {
            anchors.centerIn: parent
            spacing: Theme.Theme.spacingMedium

            Text {
                text: {
                    if (volumeOSD.muted) return "󰝟";
                    if (volumeOSD.volume >= 50) return "󰕾";
                    if (volumeOSD.volume >= 25) return "󰖀";
                    return "󰕿";
                }
                color: volumeOSD.muted ? Theme.Theme.textMuted : volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel)
                font.pixelSize: Theme.Theme.fontSizeLarge
                verticalAlignment: Text.AlignVCenter

                Behavior on color { ColorAnimation { duration: 150 } }
            }

            Rectangle {
                id: barTrack
                width: 120
                height: 6
                color: Theme.Theme.surfaceVariant
                radius: Theme.Theme.radiusTiny + 1
                anchors.verticalCenter: parent.verticalCenter
                clip: true

                Rectangle {
                    visible: volumeOSD.volume > 100
                    width: parent.width
                    height: parent.height
                    color: volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel - 1)
                    radius: Theme.Theme.radiusTiny + 1
                }

                Rectangle {
                    width: {
                        if (volumeOSD.volume <= 0) return 0;
                        var p = ((volumeOSD.volume - 1) % 100) + 1;
                        return parent.width * (p / 100);
                    }
                    height: parent.height
                    color: volumeOSD.muted ? Theme.Theme.textMuted : volumeOSD.getOverdriveColor(volumeOSD.overdriveLevel)
                    radius: Theme.Theme.radiusTiny + 1

                    Behavior on width {
                        NumberAnimation { duration: 100 }
                    }
                }
            }

            Text {
                text: volumeOSD.volume + "%"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeNormal
                verticalAlignment: Text.AlignVCenter
                width: 30
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
