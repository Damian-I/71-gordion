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

        property bool isSwitchingTabs: false
        Timer {
            id: tabSwitchTimer
            interval: Theme.Theme.animationDuration
            onTriggered: dashboardRect.isSwitchingTabs = false
        }

        Behavior on height {
            enabled: dashboardRect.isSwitchingTabs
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
                        case 0: return overviewLoader.item ? overviewLoader.item.implicitHeight : 0;
                        case 1: return mediaLoader.item ? mediaLoader.item.implicitHeight : 0;
                        case 2: return wallpaperLoader.item ? wallpaperLoader.item.implicitHeight : 0;
                        case 3: return monitorsLoader.item ? monitorsLoader.item.implicitHeight : 0;
                        default: return 0;
                    }
                }
                currentIndex: 0
                onCurrentIndexChanged: {
                    dashboardRect.isSwitchingTabs = true;
                    tabSwitchTimer.restart();
                }

                // Each tab activates only when first selected, avoiding a large
                // synchronous construction burst when the dashboard first opens.
                Loader {
                    id: overviewLoader
                    active: stackLayout.currentIndex === 0 || overviewLoader.loaded
                    property bool loaded: false
                    onActiveChanged: if (active) loaded = true
                    sourceComponent: DashOverview {
                        width: overviewLoader.width
                    }
                }

                Loader {
                    id: mediaLoader
                    active: stackLayout.currentIndex === 1 || mediaLoader.loaded
                    property bool loaded: false
                    onActiveChanged: if (active) loaded = true
                    sourceComponent: DashMedia {
                        width: mediaLoader.width
                    }
                }

                Loader {
                    id: wallpaperLoader
                    active: stackLayout.currentIndex === 2 || wallpaperLoader.loaded
                    property bool loaded: false
                    onActiveChanged: if (active) loaded = true
                    sourceComponent: DashWallpapers {
                        width: wallpaperLoader.width
                    }
                }

                Loader {
                    id: monitorsLoader
                    active: stackLayout.currentIndex === 3 || monitorsLoader.loaded
                    property bool loaded: false
                    onActiveChanged: if (active) loaded = true
                    sourceComponent: DashMonitors {
                        width: monitorsLoader.width
                    }
                }
            }
        }
    }
}
