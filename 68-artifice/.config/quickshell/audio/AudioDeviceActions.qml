import QtQuick
import Quickshell
import qs.theme as Theme

Row {
    id: actions
    spacing: 5

    property bool isHidden: false
    property bool isDefault: false
    property int sinkId: -1

    signal hideRequested()
    signal unhideRequested()
    signal setDefault()
    signal moveStream(int mouseX, int mouseY)
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()

    Rectangle {
        width: Theme.Theme.iconButtonSize
        height: Theme.Theme.iconButtonSize
        radius: Theme.Theme.iconButtonRadius
        color: mouseAreaHide.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

        Text {
            anchors.centerIn: parent
            text: actions.isHidden ? "󰈈" : "󰈉"
            color: Theme.Theme.textSecondary
            font.pixelSize: Theme.Theme.fontSizeDate
        }

        MouseArea {
            id: mouseAreaHide
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (actions.isHidden) actions.unhideRequested();
                else actions.hideRequested();
            }
            onEntered: {
                var globalPos = mouseAreaHide.mapToItem(null, mouseAreaHide.width/2, 0);
                actions.requestTooltip(actions.isHidden ? "Unhide" : "Hide", globalPos.x, globalPos.y)
            }
            onExited: actions.hideTooltip()
        }
    }

    Rectangle {
        visible: !actions.isDefault
        width: Theme.Theme.iconButtonSize
        height: Theme.Theme.iconButtonSize
        radius: Theme.Theme.iconButtonRadius
        color: mouseAreaAction.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

        Text {
            anchors.centerIn: parent
            text: actions.sinkId >= 0 ? "󰇙" : "󰄲"
            color: Theme.Theme.textSecondary
            font.pixelSize: Theme.Theme.fontSizeDate
        }

        MouseArea {
            id: mouseAreaAction
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                var tooltipText = actions.sinkId >= 0 ? "Switch Output" : "Set Default";
                var globalPos = mouseAreaAction.mapToItem(null, mouseAreaAction.width/2, 0);
                actions.requestTooltip(tooltipText, globalPos.x, globalPos.y);
            }
            onExited: actions.hideTooltip()
            onClicked: (mouse) => {
                actions.hideTooltip();
                if (actions.sinkId >= 0) {
                    actions.moveStream(mouseAreaAction.mapToItem(null, mouse.x, mouse.y).x, mouseAreaAction.mapToItem(null, mouse.x, mouse.y).y);
                } else {
                    actions.setDefault();
                }
            }
        }
    }
}
