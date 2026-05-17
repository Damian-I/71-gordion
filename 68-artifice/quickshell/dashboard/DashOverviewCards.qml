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
                    icon: Services.NightlightService.active ? "󰽥" : "󰽤",
                    label: "Nightlight",
                    value: Services.NightlightService.active ? "Active" : "Off",
                    accent: Theme.Theme.warningAccent,
                    isToggle: true,
                    onToggle: function() { Services.NightlightService.toggle(); }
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
                id: cardRect
                required property var modelData
                required property int index
                
                Layout.fillWidth: true
                
                height: modelData.label === "Volume" && !Services.AudioService.muted ? Theme.Theme.overviewCardHeight + 14 : Theme.Theme.overviewCardHeight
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

                        // Clicking the volume icon toggles mute!
                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData.label === "Volume"
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Services.AudioService.toggleMute()
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: modelData.label
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: modelData.value
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                font.bold: true
                                visible: modelData.label !== "Volume" || Services.AudioService.muted
                            }
                        }

                        // Sleek Slider for the Volume Card!
                        Rectangle {
                            id: volumeSliderBg
                            visible: modelData.label === "Volume" && !Services.AudioService.muted
                            Layout.fillWidth: true
                            Layout.preferredHeight: visible ? 6 : 0
                            height: Layout.preferredHeight
                            radius: 3
                            color: Theme.Theme.surfaceVariant
                            clip: true

                            property int overdriveLevel: Math.max(0, Math.floor((Services.AudioService.volume - 1) / 100))

                            function getOverdriveColor(level) {
                                if (level <= 0) return Theme.Theme.primary;
                                var baseColor = Theme.Theme.audioAccent || Theme.Theme.primary;
                                return Qt.lighter(baseColor, 1.0 + (level - 1) * 0.2);
                            }

                            // Layer 1: Previous overdrive level fill
                            Rectangle {
                                visible: volumeSliderBg.overdriveLevel > 0
                                width: parent.width
                                height: parent.height
                                radius: parent.radius
                                color: volumeSliderBg.getOverdriveColor(volumeSliderBg.overdriveLevel - 1)
                            }

                            // Layer 2: Main active fill
                            Rectangle {
                                width: {
                                    var vol = Services.AudioService.volume;
                                    if (vol <= 0) return 0;
                                    var p = ((vol - 1) % 100) + 1;
                                    return parent.width * (p / 100);
                                }
                                height: parent.height
                                radius: parent.radius
                                color: volumeSliderBg.getOverdriveColor(volumeSliderBg.overdriveLevel)
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -6 // Larger touch target
                                onClicked: mouse => {
                                    var base = volumeSliderBg.overdriveLevel * 100;
                                    var vol = Math.max(0, Math.min(150, Math.round(base + (mouse.x / width) * 100)));
                                    Services.AudioService.setVolume(vol);
                                }
                                onPositionChanged: mouse => {
                                    if (pressed) {
                                        var base = volumeSliderBg.overdriveLevel * 100;
                                        var vol = Math.max(0, Math.min(150, Math.round(base + (mouse.x / width) * 100)));
                                        Services.AudioService.setVolume(vol);
                                    }
                                }
                            }
                        }
                    }
                }

                // Whole-card click target for toggle cards (like Nightlight)!
                MouseArea {
                    anchors.fill: parent
                    enabled: modelData.isToggle || false
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (modelData.onToggle) {
                            modelData.onToggle();
                        }
                    }
                }

                // Wheel scroll support on the entire Volume card!
                MouseArea {
                    anchors.fill: parent
                    enabled: modelData.label === "Volume"
                    acceptedButtons: Qt.NoButton // Transparent to all hover, clicks, and drag events!
                    
                    onWheel: wheel => {
                        var step = wheel.angleDelta.y > 0 ? 2 : -2;
                        var newVol = Math.max(0, Math.min(150, Services.AudioService.volume + step));
                        Services.AudioService.setVolume(newVol);
                    }
                }
            }
        }
    }
}
