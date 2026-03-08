import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.theme as Theme

Item {
    id: mediaTab

    property var activePlayer: {
        for (var i = 0; i < Mpris.players.count; i++) {
            var p = Mpris.players.get(i);
            if (p.isPlaying) return p;
        }
        return Mpris.players.count > 0 ? Mpris.players.get(0) : null;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.Theme.spacingMedium

        Repeater {
            model: Mpris.players

            Rectangle {
                id: playerCard
                required property var modelData
                Layout.fillWidth: true
                height: Theme.Theme.mediaCardHeight
                color: Theme.Theme.surface
                radius: Theme.Theme.radiusLarge
                border.color: modelData.isPlaying ? Theme.Theme.primary : Theme.Theme.border
                border.width: Theme.Theme.borderWidth

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Theme.Theme.spacingMedium
                    spacing: Theme.Theme.spacingMedium

                    Rectangle {
                        width: Theme.Theme.mediaArtSize
                        height: Theme.Theme.mediaArtSize
                        radius: Theme.Theme.radiusMedium
                        color: Theme.Theme.surfaceVariant
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: playerCard.modelData.trackArtUrl ?? ""
                            fillMode: Image.PreserveAspectCrop
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "󰎈"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeHeader
                            visible: !parent.children[0].visible
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Theme.Theme.spacingTiny

                        Text {
                            text: playerCard.modelData.identity ?? "Media Player"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeCaption
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: playerCard.modelData.trackTitle || "No track"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            font.bold: true
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: playerCard.modelData.trackArtist || "Unknown artist"
                            color: Theme.Theme.textSecondary
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            visible: text.length > 0
                        }

                        Text {
                            text: playerCard.modelData.trackAlbum || ""
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeSmall
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            visible: text.length > 0
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingSmall

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                width: Theme.Theme.mediaControlSize
                                height: Theme.Theme.mediaControlSize
                                radius: Theme.Theme.mediaControlSize / 2
                                color: prevHover.hovered ? Theme.Theme.hover : "transparent"
                                opacity: playerCard.modelData.canGoPrevious ? 1.0 : 0.3

                                HoverHandler { id: prevHover; enabled: playerCard.modelData.canGoPrevious }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒮"
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeLarge
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: playerCard.modelData.canGoPrevious
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: playerCard.modelData.previous()
                                }
                            }

                            Rectangle {
                                width: Theme.Theme.mediaControlSize + 8
                                height: Theme.Theme.mediaControlSize + 8
                                radius: (Theme.Theme.mediaControlSize + 8) / 2
                                color: playHover.hovered ? Theme.Theme.primary : Theme.Theme.surfaceVariant

                                HoverHandler { id: playHover }

                                Text {
                                    anchors.centerIn: parent
                                    text: playerCard.modelData.isPlaying ? "󰏤" : "󰐊"
                                    color: playHover.hovered ? Theme.Theme.primaryText : Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeLarge + 2
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (playerCard.modelData.isPlaying)
                                            playerCard.modelData.pause();
                                        else
                                            playerCard.modelData.play();
                                    }
                                }
                            }

                            Rectangle {
                                width: Theme.Theme.mediaControlSize
                                height: Theme.Theme.mediaControlSize
                                radius: Theme.Theme.mediaControlSize / 2
                                color: nextHover.hovered ? Theme.Theme.hover : "transparent"
                                opacity: playerCard.modelData.canGoNext ? 1.0 : 0.3

                                HoverHandler { id: nextHover; enabled: playerCard.modelData.canGoNext }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒭"
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeLarge
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: playerCard.modelData.canGoNext
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: playerCard.modelData.next()
                                }
                            }

                            Item { Layout.fillWidth: true }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingSmall
                            visible: playerCard.modelData.length > 0

                            property real livePosition: playerCard.modelData.position

                            Timer {
                                interval: 500
                                running: playerCard.modelData.isPlaying
                                repeat: true
                                onTriggered: parent.livePosition += 0.5
                            }

                            Connections {
                                target: playerCard.modelData
                                function onPositionChanged() {
                                    parent.livePosition = playerCard.modelData.position;
                                }
                            }

                            function formatTime(seconds) {
                                if (isNaN(seconds) || seconds < 0) return "0:00";
                                var m = Math.floor(seconds / 60);
                                var s = Math.floor(seconds % 60);
                                return m + ":" + (s < 10 ? "0" : "") + s;
                            }

                            Text {
                                text: parent.formatTime(parent.livePosition)
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: Theme.Theme.progressBarHeight
                                radius: Theme.Theme.progressBarRadius
                                color: Theme.Theme.surfaceVariant

                                Rectangle {
                                    width: playerCard.modelData.length > 0
                                        ? parent.width * (Math.min(parent.parent.livePosition, playerCard.modelData.length) / playerCard.modelData.length)
                                        : 0
                                    height: parent.height
                                    radius: parent.radius
                                    color: Theme.Theme.primary

                                    Behavior on width { NumberAnimation { duration: Theme.Theme.animationDuration } }
                                }
                            }

                            Text {
                                text: parent.formatTime(playerCard.modelData.length)
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: Mpris.players.count === 0

            Column {
                anchors.centerIn: parent
                spacing: Theme.Theme.spacingMedium

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "󰎊"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.overviewClockSize
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No media playing"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeMedium
                }
            }
        }

        Item { Layout.fillHeight: true; visible: Mpris.players.count > 0 }
    }
}
