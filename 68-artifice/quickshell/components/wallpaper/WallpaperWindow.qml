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

    // Main wallpaper image
    Image {
        id: bgImage
        anchors.fill: parent
        source: wallpaperWindow.wallpaperPath ? "file://" + wallpaperWindow.wallpaperPath : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false // Ensure reloading if file changes (though path change handles it)
        
        // Simple crossfade could be added here with a specialized component, but kept simple for now
    }
    
    // Grid overlay for "texture" effect (optional, matching system theme)
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.2
        visible: false // Disabled by default, can be toggled via config later
    }
}
