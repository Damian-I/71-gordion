import QtQuick
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: nightlightIcon
    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    property bool active: Services.NightlightService.active

    signal clicked(var mouse)

    Text {
        anchors.centerIn: parent
        text: "󰖔" // Moon icon
        color: nightlightIcon.active ? Theme.Theme.accent : Theme.Theme.textMuted
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    Rectangle {
        visible: mouseArea.containsMouse
        anchors.bottom: parent.top
        anchors.bottomMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter
        width: tooltipText.width + 12
        height: 20
        color: Theme.Theme.surface
        radius: Theme.Theme.radiusSmall
        border.color: Theme.Theme.border
        border.width: 1

        Text {
            id: tooltipText
            anchors.centerIn: parent
            text: {
                if (!nightlightIcon.active) return "Night Light: Off";
                var prof = Services.NightlightService.activeProfileName;
                if (prof) return "Night Light: " + prof + " (" + Services.NightlightService.currentTemperature + "K)";
                return "Night Light: " + Services.NightlightService.currentTemperature + "K";
            }
            color: Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeSmall
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => nightlightIcon.clicked(mouse)
    }
}
