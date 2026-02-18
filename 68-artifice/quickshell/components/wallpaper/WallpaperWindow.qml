import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import "../../" as Root

PanelWindow {
    id: wallpaperWindow
    
    // Bind to background layer
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-wallpaper"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    // Property to hold current wallpaper path
    property string wallpaperPath: ""

    // Wallpaper Transition Component
    WallpaperTransition {
        id: wallpaperTransition
        anchors.fill: parent
        source: wallpaperWindow.wallpaperPath
        
        // Configurable transition duration
        duration: theme.wallpaperTransitionDuration
    }
    
    // Grid overlay for "texture" effect
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.2
        visible: false 
    }
}
