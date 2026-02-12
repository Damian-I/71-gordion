import QtQuick
import Quickshell
import Quickshell.Hyprland
import "components"


ShellRoot {
    // Create a bar for each monitor
    Variants {
        model: Quickshell.screens
        
        PanelWindow {
            property var modelData
            
            screen: modelData
            
            anchors {
                top: true
                left: true
                right: true
            }

            // NOTE: height is deprecated but not fatal
            height: 30
            
            Bar {}
        }
    }

    Launcher {
        id: launcher
    }
}

