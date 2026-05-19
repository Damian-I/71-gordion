import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: wallpaperWindow

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-wallpaper"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property string wallpaperPath: Services.WallpaperService.currentWallpaper

    WallpaperTransition {
        id: wallpaperTransition
        anchors.fill: parent
        source: wallpaperWindow.wallpaperPath
        duration: Theme.Theme.wallpaperTransitionDuration
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.Theme.background
        opacity: 0.2
        visible: false
    }
}
