import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: warningPopup

    // Show when a timer is active and there is 1 minute (60s) or less remaining.
    property bool shouldShow: Services.PowerService.isTimerActive && Services.PowerService.remainingSeconds <= 60 && Services.PowerService.remainingSeconds > 0
    visible: shouldShow

    WlrLayershell.layer: WlrLayer.Overlay // Needs to be very prominent
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-power-warning"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: Qt.rgba(0, 0, 0, 0.7) // Dim background

    // Disable clicks falling through
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }

    Rectangle {
        anchors.centerIn: parent
        width: 400
        height: 220
        color: Theme.Theme.surface
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.error
        border.width: Theme.Theme.borderWidth * 2

        Column {
            anchors.centerIn: parent
            spacing: Theme.Theme.spacingLarge
            
            Text {
                text: "⚠️ System " + Services.PowerService.scheduledActionName
                color: Theme.Theme.error
                font.pixelSize: Theme.Theme.fontSizeHeader
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Action will occur in " + Services.PowerService.remainingSeconds + " seconds"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeLarge
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Rectangle {
                width: 150
                height: Theme.Theme.buttonHeight * 1.2
                color: cancelHover.hovered ? Theme.Theme.hover : "transparent"
                border.color: Theme.Theme.text
                border.width: 1
                radius: Theme.Theme.radiusSmall
                anchors.horizontalCenter: parent.horizontalCenter

                HoverHandler { id: cancelHover }

                Text {
                    anchors.centerIn: parent
                    text: "Cancel Action"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeMedium
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Services.PowerService.cancelScheduledEvent()
                }
            }
        }
    }
}
