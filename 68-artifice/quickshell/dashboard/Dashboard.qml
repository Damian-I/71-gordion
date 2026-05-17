import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: dashboardPopup

    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-dashboard"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: dashboardPopup.visible = false
        z: -1
    }

    Rectangle {
        id: dashboardRect
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.dashboardWidth
        height: mainLayout.implicitHeight + Theme.Theme.spacingLarge * 2

        Behavior on height {
            NumberAnimation {
                duration: Theme.Theme.animationDuration
                easing.type: Easing.InOutQuad
            }
        }

        color: Theme.Theme.background
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            id: mainLayout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingMedium

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.Theme.spacingMedium

                Repeater {
                    model: ["Overview", "Media", "Wallpapers"]

                    Rectangle {
                        Layout.fillWidth: true
                        height: Theme.Theme.headerHeight
                        color: stackLayout.currentIndex === index ? Theme.Theme.surfaceVariant : "transparent"
                        radius: Theme.Theme.radiusMedium
                        border.color: hoverHandler.hovered ? Theme.Theme.surfaceVariant : "transparent"

                        HoverHandler { id: hoverHandler }

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: stackLayout.currentIndex === index ? Theme.Theme.primary : Theme.Theme.text
                            font.bold: stackLayout.currentIndex === index
                            font.pixelSize: Theme.Theme.fontSizeMedium
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: stackLayout.currentIndex = index
                        }
                    }
                }
            }

            StackLayout {
                id: stackLayout
                Layout.fillWidth: true
                Layout.preferredHeight: {
                    switch (currentIndex) {
                        case 0: return overviewTab.implicitHeight;
                        case 1: return mediaTab.implicitHeight;
                        case 2: return wallpaperTab.implicitHeight;
                        default: return 0;
                    }
                }
                currentIndex: 0

                Item {
                    id: overviewTab
                    implicitHeight: overviewColumn.implicitHeight

                    ColumnLayout {
                        id: overviewColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        spacing: Theme.Theme.spacingMedium

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Theme.Theme.overviewClockSize + Theme.Theme.spacingSmall
                            spacing: Theme.Theme.spacingLarge

                            Text {
                                id: clockText
                                text: Qt.formatTime(new Date(), "HH:mm")
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.overviewClockSize
                                font.bold: true
                                Layout.alignment: Qt.AlignVCenter

                                Timer {
                                    interval: 1000
                                    running: true
                                    repeat: true
                                    onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
                                }
                            }

                            Column {
                                Layout.alignment: Qt.AlignVCenter
                                spacing: Theme.Theme.spacingTiny

                                Text {
                                    text: Qt.formatDate(new Date(), "dddd")
                                    color: Theme.Theme.primary
                                    font.pixelSize: Theme.Theme.fontSizeLarge
                                    font.bold: true
                                }
                                Text {
                                    id: dateText
                                    text: Qt.formatDate(new Date(), "MMMM d, yyyy")
                                    color: Theme.Theme.textMuted
                                    font.pixelSize: Theme.Theme.fontSizeMedium

                                    Timer {
                                        interval: 60000
                                        running: true
                                        repeat: true
                                        onTriggered: dateText.text = Qt.formatDate(new Date(), "MMMM d, yyyy")
                                    }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                Layout.alignment: Qt.AlignVCenter
                                width: ipLabel.implicitWidth + Theme.Theme.spacingLarge * 2
                                height: Theme.Theme.buttonHeight
                                radius: Theme.Theme.radiusPill
                                color: Theme.Theme.surface
                                border.color: Theme.Theme.border
                                border.width: Theme.Theme.borderWidth

                                Text {
                                    id: ipLabel
                                    anchors.centerIn: parent
                                    text: Services.NetworkService.ipv4
                                    color: Theme.Theme.textMuted
                                    font.pixelSize: Theme.Theme.fontSizeCaption
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: Theme.Theme.borderWidth
                            color: Theme.Theme.border
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingMedium

                            Loader {
                                id: calendarLoader
                                Layout.alignment: Qt.AlignTop
                                Layout.preferredWidth: item ? item.width : 0
                                Layout.preferredHeight: item ? item.height : 0
                                source: "DashCalendar.qml"
                            }

                            DashOverviewCards {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignTop
                            }
                        }

                        DashResources {
                            Layout.fillWidth: true
                        }

                        DashNowPlaying {
                            Layout.fillWidth: true
                        }
                    }
                }

                Item {
                    id: mediaTab
                    implicitHeight: dashMedia.implicitHeight
                    DashMedia {
                        id: dashMedia
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                    }
                }

                Item {
                    id: wallpaperTab
                    implicitHeight: 620
                    height: 620

                    RowLayout {
                        id: shuffleControls
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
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
                        anchors.top: shuffleControls.bottom
                        anchors.topMargin: Theme.Theme.spacingMedium
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    GridView {
                        id: wallpaperGrid
                        anchors.top: shuffleControls.bottom
                        anchors.topMargin: 50
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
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
                                        onClicked: Services.WallpaperService.setWallpaper(modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
