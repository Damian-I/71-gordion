import QtQuick
import Quickshell.Hyprland

Row {
    spacing: 5
    
    Repeater {
        model: Hyprland.workspaces
        
        Rectangle {
            required property var modelData
            
            visible: {
                if (!Hyprland.focusedWorkspace) return false;
                return modelData.windows.length > 0 || modelData.id === Hyprland.focusedWorkspace.id;
            }
            
            width: visible ? workspaceText.width + 16 : 0
            height: 24
            radius: 4
            
            // Check if this workspace is active (works for both regular and special workspaces)
            property bool isActive: {
                if (!Hyprland.focusedWorkspace) return false;
                // Compare by ID for regular workspaces, by name for special workspaces
                if (modelData.name.startsWith("special:") && Hyprland.focusedWorkspace.name.startsWith("special:")) {
                    return modelData.name === Hyprland.focusedWorkspace.name;
                }
                return modelData.id === Hyprland.focusedWorkspace.id;
            }
            
            color: isActive ? "#89b4fa" : "#313244"
            
            Behavior on color {
                ColorAnimation { duration: 150 }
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
                
                color: isActive ? "#1e1e2e" : "#cdd6f4"
                font.pixelSize: 12
                font.bold: isActive
            }
            
            MouseArea {
                anchors.fill: parent
                
                onClicked: {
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
