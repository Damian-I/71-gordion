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
                    model: ["Overview", "Media", "Wallpapers", "Monitors"]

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
                        case 3: return monitorsTabItem.implicitHeight;
                        default: return 0;
                    }
                }
                currentIndex: 0

                Item {
                    id: overviewTab
                    implicitHeight: dashOverview.implicitHeight
                    DashOverview {
                        id: dashOverview
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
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
                    implicitHeight: dashWallpapers.implicitHeight
                    DashWallpapers {
                        id: dashWallpapers
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                    }
                }

                Item {
                    id: monitorsTabItem
                    implicitHeight: dashMonitors.implicitHeight
                    DashMonitors {
                        id: dashMonitors
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                    }
                }
            }
        }
    }
}
