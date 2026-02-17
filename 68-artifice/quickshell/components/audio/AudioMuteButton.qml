import QtQuick
import Quickshell
import "../../" as Root

Rectangle {
    Root.Theme { id: theme }

    id: muteButton
    width: theme.iconButtonSize
    height: theme.iconButtonSize
    radius: theme.iconButtonRadius
    color: mouseAreaMute.containsMouse ? theme.surfaceVariant : "transparent"

    property bool muted: false
    property string icon: "󰕾"
    property int overdriveLevel: 0

    signal clicked()

    function getOverdriveColor(level) {
        if (level <= 0) return theme.primary;
        var baseColor = "#fab387";
        return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
    }

    Text {
        anchors.centerIn: parent
        text: muteButton.muted ? "󰝟" : (muteButton.icon || "󰕾")
        color: muteButton.muted ? theme.textMuted : muteButton.getOverdriveColor(muteButton.overdriveLevel)
        font.pixelSize: 20
        font.bold: true

        Behavior on color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
        id: mouseAreaMute
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: muteButton.clicked()
    }
}
