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

        RowLayout {
            id: transitionControls
            Layout.alignment: Qt.AlignHCenter
            spacing: Theme.Theme.spacingMedium

            Text {
                text: "Transition:"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                verticalAlignment: Text.AlignVCenter
            }

            ComboBox {
                id: transitionComboBox
                model: [
                    { text: "Fade", value: "fade" },
                    { text: "Circle Reveal", value: "circle-reveal" }
                ]
                textRole: "text"
                
                currentIndex: {
                    var val = Services.WallpaperService.transitionType;
                    for (var i = 0; i < model.length; i++) {
                        if (model[i].value === val) return i;
                    }
                    return 0;
                }
                
                onActivated: index => {
                    var val = model[index].value;
                    Services.WallpaperService.setTransitionType(val);
                }

                delegate: ItemDelegate {
                    width: transitionComboBox.width
                    contentItem: Text {
                        text: modelData.text
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: highlighted ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    }
                }

                indicator: Canvas {
                    x: transitionComboBox.width - width - Theme.Theme.spacingMedium
                    y: (transitionComboBox.height - height) / 2
                    width: 10
                    height: 6
                    contextType: "2d"

                    onPaint: {
                        context.reset();
                        context.moveTo(0, 0);
                        context.lineTo(width, 0);
                        context.lineTo(width / 2, height);
                        context.closePath();
                        context.fillStyle = Theme.Theme.text;
                        context.fill();
                    }
                }

                contentItem: Text {
                    leftPadding: Theme.Theme.spacingMedium
                    rightPadding: transitionComboBox.indicator.width + transitionComboBox.spacing
                    text: transitionComboBox.displayText
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    color: Theme.Theme.text
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    implicitWidth: 150
                    implicitHeight: 30
                    color: Theme.Theme.surface
                    border.color: Theme.Theme.border
                    border.width: 1
                    radius: Theme.Theme.radiusSmall
                }

                popup: Popup {
                    y: transitionComboBox.height
                    width: transitionComboBox.width
                    implicitHeight: contentItem.implicitHeight
                    padding: 1

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: transitionComboBox.popup.visible ? transitionComboBox.delegateModel : null
                        currentIndex: transitionComboBox.highlightedIndex

                        ScrollIndicator.vertical: ScrollIndicator { }
                    }

                    background: Rectangle {
                        border.color: Theme.Theme.border
                        border.width: 1
                        radius: Theme.Theme.radiusSmall
                        color: Theme.Theme.surface
                    }
                }
            }

            Item { width: Theme.Theme.spacingLarge; height: 1 }

            Text {
                text: "Shuffle Animations:"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                verticalAlignment: Text.AlignVCenter
            }

            CheckBox {
                id: animShuffleSwitch
                checked: Services.WallpaperService.transitionShuffle
                onToggled: Services.WallpaperService.setTransitionShuffle(checked)

                indicator: Rectangle {
                    implicitWidth: Theme.Theme.checkboxSize
                    implicitHeight: Theme.Theme.checkboxSize
                    x: animShuffleSwitch.leftPadding
                    y: parent.height / 2 - height / 2
                    radius: Theme.Theme.checkboxRadius
                    color: animShuffleSwitch.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    border.color: animShuffleSwitch.checked ? Theme.Theme.primary : Theme.Theme.border
                    border.width: 1

                    Rectangle {
                        width: 10
                        height: 10
                        anchors.centerIn: parent
                        radius: Theme.Theme.radiusTiny
                        color: Theme.Theme.primary
                        visible: animShuffleSwitch.checked
                    }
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
