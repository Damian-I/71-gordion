import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme

PanelWindow {
    id: powerMenu
    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-power-menu"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: powerMenu.visible = false
    }

    Rectangle {
        id: panel
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.powerMenuWidth
        height: contentColumn.implicitHeight + Theme.Theme.spacingLarge * 2

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) powerMenu.visible = false;
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }

        Column {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingSmall

            Text {
                text: "Power"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeHeader
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                bottomPadding: Theme.Theme.spacingSmall
            }

            Text {
                text: "Hold hover to confirm"
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeSmall
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                bottomPadding: Theme.Theme.spacingSmall
            }

            PowerMenuItem {
                label: "Lock"
                icon: "󰌾"
                accentColor: Theme.Theme.primary
                confirmDuration: 800
                onTriggered: {
                    lockProcess.running = true;
                    powerMenu.visible = false;
                }
            }

            PowerMenuItem {
                label: "Sleep"
                icon: "󰒲"
                accentColor: Theme.Theme.textSecondary
                confirmDuration: 1000
                onTriggered: {
                    sleepProcess.running = true;
                    powerMenu.visible = false;
                }
            }

            PowerMenuItem {
                label: "Hibernate"
                icon: "󰋊"
                accentColor: Theme.Theme.textSecondary
                confirmDuration: 1200
                onTriggered: {
                    hibernateProcess.running = true;
                    powerMenu.visible = false;
                }
            }

            PowerMenuItem {
                label: "Log Out"
                icon: "󰍃"
                accentColor: Theme.Theme.warningAccent
                confirmDuration: 1200
                onTriggered: {
                    logoutProcess.running = true;
                    powerMenu.visible = false;
                }
            }

            PowerMenuItem {
                label: "Restart"
                icon: "󰜉"
                accentColor: Theme.Theme.warningAccent
                confirmDuration: 1500
                onTriggered: {
                    rebootProcess.running = true;
                    powerMenu.visible = false;
                }
            }

            PowerMenuItem {
                label: "Shut Down"
                icon: "⏻"
                accentColor: Theme.Theme.error
                confirmDuration: 1500
                onTriggered: {
                    shutdownProcess.running = true;
                    powerMenu.visible = false;
                }
            }
        }
    }

    // ──── System Command Processes ────
    Process {
        id: lockProcess
        command: ["loginctl", "lock-session"]
    }

    Process {
        id: sleepProcess
        command: ["systemctl", "suspend"]
    }

    Process {
        id: hibernateProcess
        command: ["systemctl", "hibernate"]
    }

    Process {
        id: logoutProcess
        command: ["hyprctl", "dispatch", "exit"]
    }

    Process {
        id: rebootProcess
        command: ["systemctl", "reboot"]
    }

    Process {
        id: shutdownProcess
        command: ["systemctl", "poweroff"]
    }
}
