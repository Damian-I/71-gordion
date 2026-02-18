import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: wallpaperPicker

    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-wallpaper-picker"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.Theme.spacingSmall

        width: 600
        height: 500
        color: Theme.Theme.background
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingMedium

            Text {
                text: "Select Wallpaper"
                font.pixelSize: Theme.Theme.fontSizeLarge
                font.bold: true
                color: Theme.Theme.text
                Layout.alignment: Qt.AlignHCenter
            }

            GridView {
                id: wallpaperGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Theme.Theme.wallpaperGridSize
                cellHeight: Theme.Theme.wallpaperGridSize

                model: Services.WallpaperService.wallpaperList

                delegate: Item {
                    width: wallpaperGrid.cellWidth
                    height: wallpaperGrid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: Theme.Theme.spacingSmall
                        color: "transparent"
                        border.color: hoverHandler.hovered ? Theme.Theme.primary : "transparent"
                        border.width: 2
                        radius: Theme.Theme.radiusMedium

                        HoverHandler { id: hoverHandler }

                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: "file://" + modelData
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 200
                            sourceSize.height: 200

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    Services.WallpaperService.setWallpaper(modelData);
                                    wallpaperPicker.visible = false;
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Theme.Theme.spacingMedium

                Button {
                    text: "Refresh"
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 40
                    onClicked: Services.WallpaperService.refreshWallpapers()

                    background: Rectangle {
                        implicitWidth: 100
                        implicitHeight: 40
                        color: parent.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                        radius: Theme.Theme.radiusMedium
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.Theme.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    text: "Close"
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 40
                    onClicked: wallpaperPicker.visible = false

                    background: Rectangle {
                        implicitWidth: 100
                        implicitHeight: 40
                        color: parent.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                        radius: Theme.Theme.radiusMedium
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.Theme.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
