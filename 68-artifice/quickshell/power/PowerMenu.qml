import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: powerMenu
    visible: false

    property bool scheduleMode: false
    onVisibleChanged: {
        if (!visible) scheduleMode = false;
    }

    function handleAction(name, immediateFunc) {
        if (scheduleMode) {
            if (Services.PowerService.scheduleCustomEvent(name, timeInput.text)) {
                powerMenu.visible = false;
            } else {
                errorAnim.start();
            }
        } else {
            immediateFunc();
            powerMenu.visible = false;
        }
    }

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

            Text {
                visible: Services.PowerService.isTimerActive
                text: "Scheduled: " + Services.PowerService.scheduledActionName + " in " + Services.PowerService.formattedRemainingTime
                color: Theme.Theme.warningAccent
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
                onTriggered: powerMenu.handleAction("Lock", () => Services.PowerService.lock())
            }

            PowerMenuItem {
                label: "Sleep"
                icon: "󰒲"
                accentColor: Theme.Theme.textSecondary
                confirmDuration: 1000
                onTriggered: powerMenu.handleAction("Sleep", () => Services.PowerService.sleep())
            }

            PowerMenuItem {
                label: "Hibernate"
                icon: "󰋊"
                accentColor: Theme.Theme.textSecondary
                confirmDuration: 1200
                onTriggered: powerMenu.handleAction("Hibernate", () => Services.PowerService.hibernate())
            }

            PowerMenuItem {
                label: "Log Out"
                icon: "󰍃"
                accentColor: Theme.Theme.warningAccent
                confirmDuration: 1200
                onTriggered: powerMenu.handleAction("Log Out", () => Services.PowerService.logout())
            }

            PowerMenuItem {
                label: "Restart"
                icon: "󰜉"
                accentColor: Theme.Theme.warningAccent
                confirmDuration: 1500
                onTriggered: powerMenu.handleAction("Restart", () => Services.PowerService.reboot())
            }

            PowerMenuItem {
                label: "Shut Down"
                icon: "⏻"
                accentColor: Theme.Theme.error
                confirmDuration: 1500
                onTriggered: powerMenu.handleAction("Shutdown", () => Services.PowerService.shutdown())
            }

            Rectangle {
                id: customTimeContainer
                visible: scheduleMode && !Services.PowerService.isTimerActive
                width: parent.width
                height: Theme.Theme.inputHeight
                color: Theme.Theme.surfaceVariant
                radius: Theme.Theme.inputRadius
                border.color: timeInput.activeFocus ? Theme.Theme.primary : "transparent"
                border.width: timeInput.activeFocus ? Theme.Theme.borderWidth : 0
                
                TextInput {
                    id: timeInput
                    anchors.fill: parent
                    anchors.margins: Theme.Theme.spacingMedium
                    anchors.leftMargin: Theme.Theme.spacingLarge
                    anchors.rightMargin: Theme.Theme.spacingLarge
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeNormal
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    selectByMouse: true
                    text: "1h"
                    
                    SequentialAnimation {
                        id: errorAnim
                        ColorAnimation { target: customTimeContainer; property: "color"; to: Theme.Theme.error; duration: 150 }
                        ColorAnimation { target: customTimeContainer; property: "color"; to: Theme.Theme.surfaceVariant; duration: 150 }
                    }
                }
            }

            PowerMenuItem {
                visible: !Services.PowerService.isTimerActive
                label: scheduleMode ? "Cancel Scheduling" : "Schedule Actions"
                icon: "󱎫"
                accentColor: Theme.Theme.warningAccent
                confirmDuration: 0
                onTriggered: scheduleMode = !scheduleMode
            }

            PowerMenuItem {
                visible: Services.PowerService.isTimerActive
                label: "Cancel Timer"
                icon: "󰅖"
                accentColor: Theme.Theme.textSecondary
                confirmDuration: 1000
                onTriggered: {
                    Services.PowerService.cancelScheduledEvent();
                    powerMenu.visible = false;
                }
            }
        }
    }
}
