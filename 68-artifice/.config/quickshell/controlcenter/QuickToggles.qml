import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

GridLayout {
    id: root

    Layout.fillWidth: true
    columns: 3
    columnSpacing: Theme.Theme.spacingSmall
    rowSpacing: Theme.Theme.spacingSmall

    ToggleButton {
        Layout.fillWidth: true
        icon: Services.NetworkService.wifiConnected ? "󰤨" : "󰤭"
        label: "Wi-Fi"
        subtitle: Services.NetworkService.wifiConnected ? Services.NetworkService.wifiSsid : "Off"
        active: Services.NetworkService.wifiConnected
        onToggled: {
            if (Services.NetworkService.wifiConnected) {
                Services.NetworkService.disconnectWifi();
            }
        }
    }

    ToggleButton {
        Layout.fillWidth: true
        icon: Services.NetworkService.vpnConnected ? "󰦝" : "󰦞"
        label: "VPN"
        subtitle: Services.NetworkService.vpnConnected ? "Connected" : "Off"
        active: Services.NetworkService.vpnConnected
        onToggled: Services.NetworkService.toggleVpn()
    }

    ToggleButton {
        Layout.fillWidth: true
        icon: Services.NightlightService.active ? "󰖔" : "󰖕"
        label: "Night Light"
        subtitle: Services.NightlightService.active ? Services.NightlightService.currentTemperature + "K" : "Off"
        active: Services.NightlightService.active
        onToggled: Services.NightlightService.toggle()
    }

    ToggleButton {
        Layout.fillWidth: true
        icon: Services.NotificationService.dndEnabled ? "󰂛" : "󰂚"
        label: "DND"
        subtitle: Services.NotificationService.dndEnabled ? "On" : "Off"
        active: Services.NotificationService.dndEnabled
        onToggled: Services.NotificationService.toggleDnd()
    }

    ToggleButton {
        Layout.fillWidth: true
        icon: "󰂯"
        label: "Bluetooth"
        subtitle: "—"
        active: false
        enabled: false
    }

    ToggleButton {
        Layout.fillWidth: true
        icon: Services.LayoutService.currentLayout === "scrolling" ? "󰯌" : "󱒎"
        label: "Layout"
        subtitle: Services.LayoutService.currentLayout === "scrolling" ? "Scroll" : "Dwindle"
        active: true
        onToggled: Services.LayoutService.toggleLayout()
    }

    component ToggleButton: Rectangle {
        id: toggle

        property string icon: ""
        property string label: ""
        property string subtitle: ""
        property bool active: false

        signal toggled()

        implicitHeight: 72
        radius: Theme.Theme.radiusLarge
        color: toggle.active
            ? Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.2)
            : Theme.Theme.surface
        border.color: toggle.active
            ? Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.4)
            : toggleMouse.containsMouse
                ? Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.5)
                : Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.2)
        border.width: Theme.Theme.borderWidth

        Behavior on color { ColorAnimation { duration: Theme.Theme.animationDuration } }
        Behavior on border.color { ColorAnimation { duration: Theme.Theme.animationDuration } }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingSmall
            spacing: 2

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: toggle.icon
                color: toggle.active ? Theme.Theme.primary : Theme.Theme.text
                font.pixelSize: Theme.Theme.iconFontSize
                font.family: "Symbols Nerd Font"
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: toggle.label
                color: toggle.active ? Theme.Theme.primary : Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeSmall
                font.bold: true
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: toggle.subtitle
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeSmall
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: toggleMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: toggle.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (toggle.enabled) toggle.toggled()
        }
    }
}
