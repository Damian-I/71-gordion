import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.theme as Theme
import qs.services as Services

Item {
    id: wallpapersTab
    implicitHeight: 620
    implicitWidth: parent ? parent.width : Theme.Theme.dashboardWidth

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.Theme.spacingMedium

        RowLayout {
            id: shuffleControls
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.Theme.spacingMedium

            Text {
                text: "Shuffle:"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                verticalAlignment: Text.AlignVCenter
            }

            CheckBox {
                id: shuffleSwitch
                checked: Services.WallpaperService.shuffleEnabled
                onToggled: Services.WallpaperService.setShuffle(checked)

                indicator: Rectangle {
                    implicitWidth: Theme.Theme.checkboxSize
                    implicitHeight: Theme.Theme.checkboxSize
                    x: shuffleSwitch.leftPadding
                    y: parent.height / 2 - height / 2
                    radius: Theme.Theme.checkboxRadius
                    color: shuffleSwitch.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    border.color: shuffleSwitch.checked ? Theme.Theme.primary : Theme.Theme.border
                    border.width: 1

                    Rectangle {
                        width: 10
                        height: 10
                        anchors.centerIn: parent
                        radius: Theme.Theme.radiusTiny
                        color: Theme.Theme.primary
                        visible: shuffleSwitch.checked
                    }
                }
            }

            Item { width: Theme.Theme.spacingLarge; height: 1 }

            Text {
                text: "Interval (min):"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                verticalAlignment: Text.AlignVCenter
            }

            SpinBox {
                id: intervalSpinBox
                from: 1
                to: 60 * 24
                value: Services.WallpaperService.shuffleInterval
                stepSize: 1
                editable: true
                onValueModified: Services.WallpaperService.setShuffleInterval(value)

                contentItem: TextInput {
                    z: 2
                    text: intervalSpinBox.textFromValue(intervalSpinBox.value, intervalSpinBox.locale)
                    font: intervalSpinBox.font
                    color: Theme.Theme.text
                    selectionColor: Theme.Theme.primary
                    selectedTextColor: Theme.Theme.text
                    horizontalAlignment: Qt.AlignHCenter
                    verticalAlignment: Qt.AlignVCenter
                    readOnly: !intervalSpinBox.editable
                    validator: intervalSpinBox.validator
                    inputMethodHints: Qt.ImhDigitsOnly
                }

                background: Rectangle {
                    implicitWidth: 100
                    implicitHeight: 30
                    color: Theme.Theme.surface
                    border.color: Theme.Theme.border
                    border.width: 1
                    radius: Theme.Theme.radiusSmall
                }
            }

            Item { width: Theme.Theme.spacingLarge; height: 1 }

            Button {
                text: "Refresh"
                onClicked: Services.WallpaperService.refreshWallpapers()

                background: Rectangle {
                    implicitWidth: 80
                    implicitHeight: 30
                    color: parent.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    radius: Theme.Theme.radiusSmall
                    border.color: Theme.Theme.border
                    border.width: 1
                }
                contentItem: Text {
                    text: parent.text
                    color: Theme.Theme.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: Theme.Theme.fontSizeMedium
                }
            }
        }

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
                    color: Theme.Theme.surface
                    radius: Theme.Theme.radiusMedium
                    clip: true

                    scale: hoverHandler.hovered ? 1.02 : 1.0
                    Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

                    HoverHandler { id: hoverHandler }

                    Image {
                        anchors.fill: parent
                        source: "file://" + modelData
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 200
                        sourceSize.height: 200
                    }

                    // Hover overlay
                    Rectangle {
                        anchors.fill: parent
                        color: Theme.Theme.surfaceVariant
                        opacity: hoverHandler.hovered ? 0.15 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }

                    // Border overlay
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        border.color: hoverHandler.hovered ? Theme.Theme.primary : Theme.Theme.border
                        border.width: Theme.Theme.borderWidth
                        radius: Theme.Theme.radiusMedium

                        Behavior on border.color { ColorAnimation { duration: 150 } }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.WallpaperService.setWallpaper(modelData)
                    }
                }
            }
        }
    }
}
