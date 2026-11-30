import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme as Theme

Text {
    id: windowTitle

    text: Hyprland.activeToplevel ? Hyprland.activeToplevel.title : ""
    color: Theme.Theme.text
    font.pixelSize: Theme.Theme.fontSizeNormal
    font.bold: true
    elide: Text.ElideRight
    maximumLineCount: 1

    visible: text !== ""
}
