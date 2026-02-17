import QtQuick
import Quickshell
import "../../" as Root

Row {
    Root.Theme { id: theme }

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

    // Hide/Unhide Button
    Rectangle {
        width: theme.iconButtonSize
        height: theme.iconButtonSize
        radius: theme.iconButtonRadius
        color: mouseAreaHide.containsMouse ? theme.surfaceVariant : "transparent"

        Text {
            anchors.centerIn: parent
            text: actions.isHidden ? "󰈈" : "󰈉" // Eye / Eye-off
            color: theme.textSecondary
            font.pixelSize: 18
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

    // Context Action Button (Set Default or Move Stream)
    Rectangle {
        visible: !actions.isDefault
        width: theme.iconButtonSize
        height: theme.iconButtonSize
        radius: theme.iconButtonRadius
        color: mouseAreaAction.containsMouse ? theme.surfaceVariant : "transparent"

        Text {
            anchors.centerIn: parent
            text: actions.sinkId >= 0 ? "󰇙" : "󰄲"
            color: theme.textSecondary
            font.pixelSize: 18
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
