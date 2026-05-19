import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.theme as Theme

Item {
    id: mediaTab
    implicitHeight: mediaColumn.implicitHeight
    implicitWidth: parent ? parent.width : Theme.Theme.dashboardWidth
    property int validPlayerCount: 0

    ColumnLayout {
        id: mediaColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Theme.Theme.spacingMedium

        Repeater {
            model: Mpris.players

            Rectangle {
                id: playerCard
                required property var modelData
                
                property bool isValid: modelData.trackTitle && modelData.trackTitle.trim() !== ""
                property bool _counted: false
                
                onIsValidChanged: {
                    if (isValid && !_counted) {
                        mediaTab.validPlayerCount++;
                        _counted = true;
                    } else if (!isValid && _counted) {
                        mediaTab.validPlayerCount--;
                        _counted = false;
                    }
                }
                Component.onCompleted: {
                    if (isValid && !_counted) {
                        mediaTab.validPlayerCount++;
                        _counted = true;
                    }
                }
                Component.onDestruction: {
                    if (_counted) {
                        mediaTab.validPlayerCount--;
                    }
                }

                visible: isValid
                Layout.fillWidth: true
                Layout.preferredHeight: isValid ? 180 : 0
                height: Layout.preferredHeight
                radius: Theme.Theme.radiusLarge
                clip: true
                color: Theme.Theme.surface

                scale: playerHover.hovered ? 1.02 : 1.0
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

                HoverHandler { id: playerHover }

                // Background Art for Glassmorphism effect
                Image {
                    anchors.fill: parent
                    source: playerCard.modelData.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    visible: source !== ""
                    opacity: 0.4
                    
                    Behavior on opacity { NumberAnimation { duration: 300 } }
                }

                // Dark gradient overlay to ensure text readability
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.7) }
                        GradientStop { position: 1.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.95) }
                    }
                }

                // Hover overlay to match overview card's responsive background
                Rectangle {
                    anchors.fill: parent
                    color: Theme.Theme.surfaceVariant
                    opacity: playerHover.hovered ? 0.15 : 0.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                // Border overlay
                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: playerHover.hovered ? Theme.Theme.primary : Theme.Theme.border
                    border.width: Theme.Theme.borderWidth
                    radius: Theme.Theme.radiusLarge

                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Theme.Theme.spacingLarge
                    spacing: Theme.Theme.spacingLarge

                    // Album Art Box
                    Rectangle {
                        width: 120
                        height: 120
                        radius: Theme.Theme.radiusMedium
                        color: Theme.Theme.surfaceVariant
                        clip: true
                        
                        // subtle shadow effect could be added here if QT graphical effects were loaded, 
                        // but we rely on border and clean shapes.
                        border.color: Theme.Theme.border
                        border.width: 1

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
                            font.pixelSize: Theme.Theme.fontSizeHeader * 1.5
                            visible: !parent.children[0].visible
                        }
                    }

                    // Content & Controls
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Theme.Theme.spacingTiny

                        Text {
                            text: playerCard.modelData.identity ?? "Media Player"
                            color: Theme.Theme.primary
                            font.pixelSize: Theme.Theme.fontSizeCaption
                            font.bold: true
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: playerCard.modelData.trackTitle || "No track"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeHeader
                            font.bold: true
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: playerCard.modelData.trackArtist || "Unknown artist"
                            color: Theme.Theme.textSecondary
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            visible: text.length > 0
                        }

                        Item { Layout.fillHeight: true }

                        // Progress Bar
                        RowLayout {
                            id: progressBarLayout
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingSmall
                            visible: playerCard.modelData.length > 0 && playerCard.modelData.length < 360000 // hide for infinite/live streams

                            property real livePosition: playerCard.modelData.position

                            Timer {
                                interval: 500
                                running: playerCard.modelData.isPlaying
                                repeat: true
                                onTriggered: progressBarLayout.livePosition += 0.5
                            }

                            Connections {
                                target: playerCard.modelData
                                function onPositionChanged() {
                                    progressBarLayout.livePosition = playerCard.modelData.position;
                                }
                                function onTrackTitleChanged() {
                                    progressBarLayout.livePosition = 0;
                                }
                                function onLengthChanged() {
                                    progressBarLayout.livePosition = 0;
                                }
                            }

                            function formatTime(seconds) {
                                if (isNaN(seconds) || seconds < 0) return "0:00";
                                var m = Math.floor(seconds / 60);
                                var s = Math.floor(seconds % 60);
                                return m + ":" + (s < 10 ? "0" : "") + s;
                            }

                            Text {
                                text: progressBarLayout.formatTime(progressBarLayout.livePosition)
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: Theme.Theme.progressBarHeight
                                radius: Theme.Theme.progressBarRadius
                                color: Qt.rgba(Theme.Theme.surfaceVariant.r, Theme.Theme.surfaceVariant.g, Theme.Theme.surfaceVariant.b, 0.5)

                                Rectangle {
                                    width: playerCard.modelData.length > 0
                                        ? parent.width * (Math.min(progressBarLayout.livePosition, playerCard.modelData.length) / playerCard.modelData.length)
                                        : 0
                                    height: parent.height
                                    radius: parent.radius
                                    color: Theme.Theme.primary

                                    Behavior on width { NumberAnimation { duration: 200 } }
                                }
                            }

                            Text {
                                text: progressBarLayout.formatTime(playerCard.modelData.length)
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }
                        }

                        // LIVE Indicator (replaces progress bar for streams)
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingSmall
                            visible: playerCard.modelData.length <= 0 || playerCard.modelData.length >= 360000

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: "#FF4B4B"
                                
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    running: parent.visible && playerCard.modelData.isPlaying
                                    NumberAnimation { to: 0.2; duration: 800 }
                                    NumberAnimation { to: 1.0; duration: 800 }
                                }
                            }
                            
                            Text {
                                text: "LIVE"
                                color: "#FF4B4B"
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                font.bold: true
                                font.letterSpacing: 1
                            }
                            
                            Item { Layout.fillWidth: true }
                        }

                        // Playback Controls
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.Theme.spacingMedium

                            Item { Layout.fillWidth: true }

                            Rectangle {
                                width: 40
                                height: 40
                                radius: 20
                                color: prevHover.hovered ? Theme.Theme.hover : "transparent"
                                opacity: playerCard.modelData.canGoPrevious ? 1.0 : 0.3

                                HoverHandler { id: prevHover; enabled: playerCard.modelData.canGoPrevious }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒮"
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeLarge + 2
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: playerCard.modelData.canGoPrevious
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: playerCard.modelData.previous()
                                }
                            }

                            Rectangle {
                                width: 50
                                height: 50
                                radius: 25
                                color: playHover.hovered ? Qt.lighter(Theme.Theme.primary, 1.2) : Theme.Theme.primary
                                
                                Behavior on color { ColorAnimation { duration: 150 } }

                                HoverHandler { id: playHover }

                                Text {
                                    anchors.centerIn: parent
                                    text: playerCard.modelData.isPlaying ? "󰏤" : "󰐊"
                                    color: Theme.Theme.background
                                    font.pixelSize: Theme.Theme.fontSizeHeader + 4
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
                                width: 40
                                height: 40
                                radius: 20
                                color: nextHover.hovered ? Theme.Theme.hover : "transparent"
                                opacity: playerCard.modelData.canGoNext ? 1.0 : 0.3

                                HoverHandler { id: nextHover; enabled: playerCard.modelData.canGoNext }

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰒭"
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeLarge + 2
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
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 180
            visible: mediaTab.validPlayerCount === 0

            Column {
                anchors.centerIn: parent
                spacing: Theme.Theme.spacingMedium

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "󰎊"
                    color: Theme.Theme.surfaceVariant
                    font.pixelSize: 80
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No media playing"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeMedium
                }
            }
        }
    }
}
