import QtQuick
import Quickshell
import qs.theme as Theme

Rectangle {
    id: muteButton
    width: Theme.Theme.iconButtonSize
    height: Theme.Theme.iconButtonSize
    radius: Theme.Theme.iconButtonRadius
    color: mouseAreaMute.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

    property bool muted: false
    property string icon: "󰕾"
    property int overdriveLevel: 0

    signal clicked()

    function getOverdriveColor(level) {
        if (level <= 0) return Theme.Theme.primary;
        var baseColor = Theme.Theme.audioAccent;
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }

    Text {
        anchors.centerIn: parent
        text: muteButton.muted ? "󰝟" : (muteButton.icon || "󰕾")
        color: muteButton.muted ? Theme.Theme.textMuted : muteButton.getOverdriveColor(muteButton.overdriveLevel)
        font.pixelSize: Theme.Theme.iconFontSize
        font.bold: true
        Behavior on color { ColorAnimation { duration: Theme.Theme.animationDuration } }
    }

    MouseArea {
        id: mouseAreaMute
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: muteButton.clicked()
    }
}
