import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.theme as Theme
import qs.services as Services

Column {
    id: cards
    spacing: Theme.Theme.overviewCardSpacing

    property string uptimeText: "..."

    Process {
        id: uptimeProcess
        command: ["cat", "/proc/uptime"]
        stdout: SplitParser {
            onRead: data => {
                var seconds = Math.floor(parseFloat(data.split(" ")[0]));
                var days = Math.floor(seconds / 86400);
                var hours = Math.floor((seconds % 86400) / 3600);
                var mins = Math.floor((seconds % 3600) / 60);
                if (days > 0)
                    cards.uptimeText = days + "d " + hours + "h " + mins + "m";
                else if (hours > 0)
                    cards.uptimeText = hours + "h " + mins + "m";
                else
                    cards.uptimeText = mins + "m";
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: uptimeProcess.running = true
    }

    Component.onCompleted: uptimeProcess.running = true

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
                value: cards.uptimeText,
                accent: Theme.Theme.textSecondary
            }
        ]

        Rectangle {
            required property var modelData
            required property int index
            width: cards.width
            height: Theme.Theme.overviewCardHeight
            radius: Theme.Theme.radiusMedium
            color: cardHover.hovered ? Theme.Theme.hover : Theme.Theme.surface
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth

            HoverHandler { id: cardHover }

            Row {
                anchors.fill: parent
                anchors.leftMargin: Theme.Theme.spacingMedium
                anchors.rightMargin: Theme.Theme.spacingMedium
                spacing: Theme.Theme.spacingMedium

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.icon
                    color: modelData.accent
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeNormal
                    width: 90
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.value
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    font.bold: true
                }
            }
        }
    }

    Rectangle {
        id: nowPlayingCard
        width: cards.width
        height: Theme.Theme.overviewCardHeight
        radius: Theme.Theme.radiusMedium
        color: npHover.hovered ? Theme.Theme.hover : Theme.Theme.surface
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        property var player: Mpris.players.count > 0 ? Mpris.players.get(0) : null

        HoverHandler { id: npHover }

        Row {
            anchors.fill: parent
            anchors.leftMargin: Theme.Theme.spacingMedium
            anchors.rightMargin: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: nowPlayingCard.player && nowPlayingCard.player.isPlaying ? "󰐊" : "󰎈"
                color: nowPlayingCard.player && nowPlayingCard.player.isPlaying ? Theme.Theme.primary : Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeLarge
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Playing"
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeNormal
                width: 90
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (!nowPlayingCard.player || !nowPlayingCard.player.trackTitle) return "Nothing playing";
                    var t = nowPlayingCard.player.trackTitle;
                    if (nowPlayingCard.player.trackArtist) t += " — " + nowPlayingCard.player.trackArtist;
                    return t;
                }
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                font.bold: true
                elide: Text.ElideRight
                width: parent.width - 90 - Theme.Theme.fontSizeLarge - Theme.Theme.spacingMedium * 4
            }
        }
    }
}
