import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Row {
    spacing: Theme.Theme.spacingSmall

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            required property var modelData

            visible: {
                if (!Hyprland.focusedWorkspace) return false;
                if (modelData.windows === undefined) return true;
                return modelData.windows.length > 0 || modelData.id === Hyprland.focusedWorkspace.id;
            }

            width: visible ? workspaceText.width + Theme.Theme.workspacePadding : 0
            height: Theme.Theme.workspaceHeight
            radius: Theme.Theme.radiusSmall

            property bool isActive: {
                if (!Hyprland.focusedWorkspace) return false;
                if (modelData.name.startsWith("special:") && Hyprland.focusedWorkspace.name.startsWith("special:")) {
                    return modelData.name === Hyprland.focusedWorkspace.name;
                }
                return modelData.id === Hyprland.focusedWorkspace.id;
            }

            color: isActive ? Theme.Theme.primary : Theme.Theme.surface

            Behavior on color {
                ColorAnimation { duration: Theme.Theme.animationDuration }
            }

            Text {
                id: workspaceText
                anchors.centerIn: parent

                text: {
                    if (modelData.name.startsWith("special:")) {
                        return modelData.name.substring(8);
                    }
                    return modelData.id;
                }

                color: isActive ? Theme.Theme.primaryText : Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeNormal
                font.bold: isActive
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        Services.WorkspaceService.toggleOverview()
                    } else {
                        if (modelData.name.startsWith("special:")) {
                            Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"" + modelData.name.substring(8) + "\")");
                        } else {
                            Hyprland.dispatch("hl.dsp.focus({workspace=\"" + modelData.id + "\"})");
                        }
                    }
                }
            }
        }
    }
}
