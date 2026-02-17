import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import "../../" as Root

Row {
    Root.Theme { id: theme }
    
    spacing: theme.spacingSmall
    
    Process {
        id: openOverview
        command: ["quickshell", "ipc", "-c", Qt.resolvedUrl("../../overview").toString().replace("file://", ""), "call", "overview", "toggle"]
        stdout: SplitParser { onRead: data => console.log("Overview IPC stdout:", data) }
        stderr: SplitParser { onRead: data => console.log("Overview IPC stderr:", data) }
    }
    
    Repeater {
        model: Hyprland.workspaces
        
        Rectangle {
            required property var modelData
            
            visible: {
                if (!Hyprland.focusedWorkspace) return false;
                // If windows is undefined, assume it should be visible (prevents hiding quirks)
                if (modelData.windows === undefined) return true;
                return modelData.windows.length > 0 || modelData.id === Hyprland.focusedWorkspace.id;
            }
            
            width: visible ? workspaceText.width + theme.workspacePadding : 0
            height: theme.workspaceHeight
            radius: theme.radiusSmall
            
            property bool isActive: {
                if (!Hyprland.focusedWorkspace) return false;
                if (modelData.name.startsWith("special:") && Hyprland.focusedWorkspace.name.startsWith("special:")) {
                    return modelData.name === Hyprland.focusedWorkspace.name;
                }
                return modelData.id === Hyprland.focusedWorkspace.id;
            }
            
            color: isActive ? theme.primary : theme.surface
            
            Behavior on color {
                ColorAnimation { duration: theme.animationDuration }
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
                
                color: isActive ? theme.primaryText : theme.text
                font.pixelSize: theme.fontSizeNormal
                font.bold: isActive
            }
            
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        openOverview.running = true
                    } else {
                        if (modelData.name.startsWith("special:")) {
                            Hyprland.dispatch("togglespecialworkspace " + modelData.name.substring(8));
                        } else {
                            Hyprland.dispatch("workspace " + modelData.id);
                        }
                    }
                }
            }
        }
    }
}
