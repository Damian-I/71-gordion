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

Rectangle {
    id: root

    height: Theme.Theme.barHeight
    width: parent.width
    color: Theme.Theme.background

    property var activeScreen

    signal toggleDashboard()

    function closePanels(except) {
        if (except !== notificationCenterLoader && notificationCenterLoader.active) notificationCenterLoader.item.visible = false
        if (except !== clipboardManagerLoader && clipboardManagerLoader.active) clipboardManagerLoader.item.showing = false
        if (except !== updateManagerLoader && updateManagerLoader.active) updateManagerLoader.item.visible = false
        if (except !== audioControlCenterLoader && audioControlCenterLoader.active) audioControlCenterLoader.item.visible = false
        if (except !== networkPanelLoader && networkPanelLoader.active) networkPanelLoader.item.visible = false
        if (except !== powerMenuLoader && powerMenuLoader.active) powerMenuLoader.item.visible = false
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

        StatusTray {
            onClicked: {}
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
                if (!clipboardManagerLoader.active) {
                    clipboardManagerLoader.active = true;
                } else {
                    if (!clipboardManagerLoader.item.showing) closePanels(clipboardManagerLoader)
                    clipboardManagerLoader.item.showing = !clipboardManagerLoader.item.showing
                }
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

    // ──── Panel Loaders ────
    Loader {
        id: clipboardManagerLoader
        active: false
        source: Qt.resolvedUrl("../clipboard/ClipboardManager.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            closePanels(clipboardManagerLoader)
            item.showing = true
        }
    }

    Loader {
        id: notificationCenterLoader
        active: false
        source: Qt.resolvedUrl("../notifications/NotificationCenter.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            closePanels(notificationCenterLoader)
            item.visible = true
        }
    }

    Loader {
        id: updateManagerLoader
        active: false
        source: Qt.resolvedUrl("../updates/UpdateManager.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            closePanels(updateManagerLoader)
            item.visible = true
        }
    }

    Loader {
        id: audioControlCenterLoader
        active: true
        source: Qt.resolvedUrl("../audio/AudioControlCenter.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.visible = false
        }
    }

    Loader {
        id: networkPanelLoader
        active: false
        source: Qt.resolvedUrl("../network/NetworkPanel.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            item.vpnConnected = Qt.binding(() => networkIcon.vpnConnected)
            closePanels(networkPanelLoader)
            item.visible = true
        }
    }

    Loader {
        id: powerMenuLoader
        active: false
        source: Qt.resolvedUrl("../power/PowerMenu.qml")
        onLoaded: {
            item.screen = Qt.binding(() => root.activeScreen)
            closePanels(powerMenuLoader)
            item.visible = true
        }
    }
}
