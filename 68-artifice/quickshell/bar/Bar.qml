import QtQuick
import Quickshell.Hyprland
import qs.theme as Theme
import qs.services as Services
import qs.audio
import qs.network
import qs.notifications
import qs.updates
import qs.clipboard
import qs.power
import qs.cheatsheet
import qs.nightlight
import qs.controlcenter

Rectangle {
    id: root

    height: Theme.Theme.barHeight
    width: parent.width
    color: Theme.Theme.background

    property var activeScreen

    signal toggleDashboard()

    function closePanels(except) {
        if (except !== notificationCenterLoader && notificationCenterLoader.active) notificationCenterLoader.item.visible = false
        if (except !== clipboard && clipboard.showing) clipboard.close()
        if (except !== updateManagerLoader && updateManagerLoader.active) updateManagerLoader.item.visible = false
        if (except !== audioControlCenterLoader && audioControlCenterLoader.active) audioControlCenterLoader.item.visible = false
        if (except !== networkPanelLoader && networkPanelLoader.active) networkPanelLoader.item.visible = false
        if (except !== powerMenuLoader && powerMenuLoader.active) powerMenuLoader.item.visible = false
        if (except !== cheatSheetLoader && cheatSheetLoader.active) cheatSheetLoader.item.visible = false
        if (except !== nightlightPanelLoader && nightlightPanelLoader.active) nightlightPanelLoader.item.visible = false
        if (except !== controlCenterLoader && controlCenterLoader.active && controlCenterLoader.item) controlCenterLoader.item.close()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: closePanels(null)
        z: -1
    }

    // ──── Left side ────
    Row {
        anchors {
            left: parent.left
            leftMargin: Theme.Theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: Theme.Theme.spacingMedium

        Workspaces {}

        WindowTitle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Theme.Theme.windowTitleMaxWidth)
        }
    }

    // ──── Center ────
    Row {
        anchors.centerIn: parent
        spacing: Theme.Theme.spacingMedium

        DateTime {
            id: dateTime
            onClicked: (mouse) => root.toggleDashboard()
        }
    }

    // ──── Right side ────
    Row {
        anchors {
            right: parent.right
            rightMargin: Theme.Theme.barPadding
            verticalCenter: parent.verticalCenter
        }
        spacing: Theme.Theme.spacingMedium

        ObsIndicator {}

        StatusTray {
            onClicked: {}
        }

        LayoutIndicator {}

        CheatSheetIcon {
            id: cheatSheetIcon
            onClicked: {
                if (!cheatSheetLoader.active) {
                    cheatSheetLoader.active = true;
                } else {
                    if (!cheatSheetLoader.item.visible) closePanels(cheatSheetLoader)
                    cheatSheetLoader.item.visible = !cheatSheetLoader.item.visible
                }
            }
        }

        NetworkIcon {
            id: networkIcon
            onClicked: {
                if (!networkPanelLoader.active) {
                    networkPanelLoader.active = true;
                } else {
                    if (!networkPanelLoader.item.visible) closePanels(networkPanelLoader)
                    networkPanelLoader.item.visible = !networkPanelLoader.item.visible
                }
            }
        }

        VolumeIcon {
            id: volumeIcon
            activeScreen: root.activeScreen
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    if (!audioControlCenterLoader.item.visible) closePanels(audioControlCenterLoader)
                    audioControlCenterLoader.item.visible = !audioControlCenterLoader.item.visible
                } else {
                    volumeIcon.toggleMute()
                }
            }
        }

        NightlightIcon {
            id: nightlightIcon
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    if (!nightlightPanelLoader.active) {
                        nightlightPanelLoader.active = true;
                    } else {
                        if (!nightlightPanelLoader.item.visible) closePanels(nightlightPanelLoader)
                        nightlightPanelLoader.item.visible = !nightlightPanelLoader.item.visible
                    }
                } else {
                    Services.NightlightService.toggle()
                }
            }
        }

        UpdateIcon {
            id: updateIcon
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    Services.UpdateService.checkUpdates()
                } else {
                    if (!updateManagerLoader.active) {
                        updateManagerLoader.active = true;
                    } else {
                        if (!updateManagerLoader.item.visible) closePanels(updateManagerLoader)
                        updateManagerLoader.item.visible = !updateManagerLoader.item.visible
                    }
                }
            }
        }

        ClipboardIcon {
            onClicked: {
                clipboard.screen = root.activeScreen;
                clipboard.toggle();
            }
        }

        NotificationBell {
            count: Services.NotificationService.unreadCount
            dndEnabled: Services.NotificationService.dndEnabled
            onClicked: {
                if (!notificationCenterLoader.active) {
                    notificationCenterLoader.active = true;
                } else {
                    if (!notificationCenterLoader.item.visible) closePanels(notificationCenterLoader)
                    notificationCenterLoader.item.visible = !notificationCenterLoader.item.visible
                }
                Services.NotificationService.markAllRead()
            }
            onDndToggled: Services.NotificationService.toggleDnd()
        }

        Rectangle {
            id: controlCenterIcon
            width: Theme.Theme.barItemWidth
            height: Theme.Theme.barItemHeight
            color: ccIconMouse.containsMouse ? Theme.Theme.hover : "transparent"
            radius: Theme.Theme.radiusMedium

            Text {
                anchors.centerIn: parent
                text: "󰒓"
                color: (controlCenterLoader.active && controlCenterLoader.item && controlCenterLoader.item.showing)
                    ? Theme.Theme.primary : Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                font.family: "Symbols Nerd Font"
            }

            MouseArea {
                id: ccIconMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!controlCenterLoader.active) {
                        controlCenterLoader.active = true;
                    } else if (controlCenterLoader.item) {
                        if (!controlCenterLoader.item.showing) closePanels(controlCenterLoader)
                        controlCenterLoader.item.toggle();
                    }
                }
            }
        }

        PowerIcon {
            onClicked: {
                if (!powerMenuLoader.active) {
                    powerMenuLoader.active = true;
                } else {
                    if (!powerMenuLoader.item.visible) closePanels(powerMenuLoader)
                    powerMenuLoader.item.visible = !powerMenuLoader.item.visible
                }
            }
        }
    }




    Loader {
        id: notificationCenterLoader
        active: false
        sourceComponent: Component { NotificationCenter {
            screen: root.activeScreen
            onVisibleChanged: if (!visible) notificationCenterLoader.active = false
        }}
        onLoaded: {
            closePanels(notificationCenterLoader)
            item.visible = true
        }
    }

    Loader {
        id: updateManagerLoader
        active: false
        sourceComponent: Component { UpdateManager {
            screen: root.activeScreen
            onVisibleChanged: if (!visible) updateManagerLoader.active = false
        }}
        onLoaded: {
            closePanels(updateManagerLoader)
            item.visible = true
        }
    }

    Loader {
        id: audioControlCenterLoader
        active: true
        sourceComponent: Component { AudioControlCenter {
            screen: root.activeScreen
            visible: false
        }}
    }

    Loader {
        id: networkPanelLoader
        active: false
        sourceComponent: Component { NetworkPanel {
            screen: root.activeScreen
            vpnConnected: networkIcon.vpnConnected
        }}
        onLoaded: {
            closePanels(networkPanelLoader)
            item.visible = true
        }
    }

    Loader {
        id: powerMenuLoader
        active: false
        sourceComponent: Component { PowerMenu {
            screen: root.activeScreen
        }}
        onLoaded: {
            closePanels(powerMenuLoader)
            item.visible = true
        }
    }

    Loader {
        id: cheatSheetLoader
        active: false
        sourceComponent: Component { CheatSheetPanel {} }
        onLoaded: {
            closePanels(cheatSheetLoader)
            item.visible = true
        }
    }

    Loader {
        id: nightlightPanelLoader
        active: false
        sourceComponent: Component { NightlightPanel {
            screen: root.activeScreen
        }}
        onLoaded: {
            closePanels(nightlightPanelLoader)
            item.visible = true
        }
    }

    Loader {
        id: controlCenterLoader
        active: false
        sourceComponent: Component { ControlCenter {
            activeScreen: root.activeScreen
        }}
        onLoaded: {
            closePanels(controlCenterLoader)
            item.open()
        }
    }
}
