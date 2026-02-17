import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../" as Root

Text {
    Root.Theme { id: theme }
    
    id: windowTitle
    
    text: Hyprland.activeToplevel ? Hyprland.activeToplevel.title : ""
    color: theme.text
    font.pixelSize: theme.fontSizeNormal
    font.bold: true
    elide: Text.ElideRight
    maximumLineCount: 1
    
    visible: text !== ""
}
