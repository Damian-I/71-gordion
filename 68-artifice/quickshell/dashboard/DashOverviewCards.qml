import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.theme as Theme
import qs.services as Services

ColumnLayout {
    id: cards
    spacing: Theme.Theme.overviewCardSpacing

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.Theme.overviewCardSpacing

        Repeater {
            model: [
                {
                    icon: Services.AudioService.muted ? "󰝟"
                        : Services.AudioService.volume >= 50 ? "󰕾"
                        : Services.AudioService.volume >= 25 ? "󰖀" : "󰕿",
                    label: "Volume",
                    value: Services.AudioService.muted ? "Muted" : Services.AudioService.volume + "%",
                    accent: Theme.Theme.audioAccent
                },
                {
                    icon: Services.NetworkService.ethernetConnected ? "󰈀"
                        : Services.NetworkService.wifiConnected ? "󰤨" : "󰤭",
                    label: "Network",
                    value: Services.NetworkService.ethernetConnected ? "Ethernet"
                        : Services.NetworkService.wifiConnected ? "WiFi" : "Disconnected",
                    accent: Theme.Theme.primary
                },
                {
                    icon: "󰏔",
                    label: "Updates",
                    value: Services.UpdateService.updateCount > 0
                        ? Services.UpdateService.updateCount + " available"
                        : "Up to date",
                    accent: Services.UpdateService.updateCount > 0 ? Theme.Theme.warningAccent : Theme.Theme.primary
                },
                {
                    icon: "󰂚",
                    label: "Notifications",
                    value: Services.NotificationService.unreadCount > 0
                        ? Services.NotificationService.unreadCount + " unread"
                        : "All read",
                    accent: Services.NotificationService.unreadCount > 0 ? Theme.Theme.accent : Theme.Theme.primary
                },
                {
                    icon: "󱑎",
                    label: "Uptime",
                    value: Services.SystemService.uptimeText,
                    accent: Theme.Theme.textSecondary
                }
            ]

            Rectangle {
                required property var modelData
                required property int index
                
                Layout.fillWidth: true
                
                height: Theme.Theme.overviewCardHeight
                radius: Theme.Theme.radiusLarge
                color: cardHover.hovered ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                border.color: cardHover.hovered ? Theme.Theme.primary : Theme.Theme.border
                border.width: Theme.Theme.borderWidth
                
                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }
                
                // Scale animation for premium feel
                scale: cardHover.hovered ? 1.02 : 1.0
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

                HoverHandler { id: cardHover }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.Theme.spacingMedium
                    anchors.rightMargin: Theme.Theme.spacingMedium
                    spacing: Theme.Theme.spacingMedium

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: Qt.rgba(modelData.accent.r, modelData.accent.g, modelData.accent.b, 0.15)
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon
                            color: modelData.accent
                            font.pixelSize: Theme.Theme.fontSizeLarge
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        
                        Text {
                            text: modelData.label
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeSmall
                            Layout.fillWidth: true
                        }

                        Text {
                            text: modelData.value
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            font.bold: true
                            Layout.fillWidth: true
                            fontSizeMode: Text.HorizontalFit
                            minimumPixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

}
