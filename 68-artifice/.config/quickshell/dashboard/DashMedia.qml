import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell.Services.Mpris
import qs.theme as Theme
import qs.services as Services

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
                property bool showLyrics: false
                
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
                Layout.preferredHeight: isValid ? (showLyrics ? 440 : 180) : 0
                height: Layout.preferredHeight
                
                Behavior on Layout.preferredHeight {
                    NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
                }
                
                radius: Theme.Theme.radiusLarge
                clip: true
                color: Theme.Theme.surface

                scale: playerHover.hovered ? 1.02 : 1.0
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }


                HoverHandler { id: playerHover }


                Image {
                    id: bgArt
                    anchors.fill: parent
                    source: playerCard.modelData.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    visible: false // Hidden, drawn by MultiEffect
                    asynchronous: true
                    sourceSize: Qt.size(64, 64) // Massive memory optimization
                }

                MultiEffect {
                    anchors.fill: parent
                    source: bgArt
                    visible: bgArt.status === Image.Ready
                    blurEnabled: true
                    blurMax: 64
                    blur: 1.0
                    saturation: playerCard.modelData.identity === "Plexamp" ? 0.6 : 0.3
                    brightness: 0.1
                    opacity: playerCard.modelData.identity === "Plexamp" ? 1.0 : 0.8
                    
                    Behavior on opacity { NumberAnimation { duration: 300 } }
                }


                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.4) }
                        GradientStop { position: 1.0; color: Qt.rgba(Theme.Theme.background.r, Theme.Theme.background.g, Theme.Theme.background.b, 0.85) }
                    }
                }


                Rectangle {
                    anchors.fill: parent
                    color: Theme.Theme.surfaceVariant
                    opacity: playerHover.hovered ? 0.15 : 0.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }


                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: playerHover.hovered ? Theme.Theme.primary : Theme.Theme.border
                    border.width: Theme.Theme.borderWidth
                    radius: Theme.Theme.radiusLarge

                    Behavior on border.color { ColorAnimation { duration: 150 } }
                }

                ColumnLayout {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: Theme.Theme.spacingLarge
                    spacing: Theme.Theme.spacingMedium

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 140
                        spacing: Theme.Theme.spacingLarge


                        Rectangle {
                            width: 120
                            height: 120
                            radius: Theme.Theme.radiusMedium
                            color: Theme.Theme.surfaceVariant
                            clip: true
                            

                            border.color: Theme.Theme.border
                            border.width: 1

                            Image {
                                anchors.fill: parent
                                source: playerCard.modelData.trackArtUrl ?? ""
                                fillMode: Image.PreserveAspectCrop
                                visible: status === Image.Ready
                                asynchronous: true
                                sourceSize: Qt.size(120, 120) // Exact fit, saves RAM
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


                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.Theme.spacingSmall
                                visible: playerCard.modelData.length <= 0 || playerCard.modelData.length >= 360000

                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: Theme.Theme.live
                                    
                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: parent.visible && playerCard.modelData.isPlaying
                                        NumberAnimation { to: 0.2; duration: 800 }
                                        NumberAnimation { to: 1.0; duration: 800 }
                                    }
                                }
                                
                                Text {
                                    text: "LIVE"
                                    color: Theme.Theme.live
                                    font.pixelSize: Theme.Theme.fontSizeSmall
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                
                                Item { Layout.fillWidth: true }
                            }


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

                                Rectangle {
                                    width: 40
                                    height: 40
                                    radius: 20
                                    color: lyricsHover.hovered ? Theme.Theme.hover : "transparent"
                                    border.color: playerCard.showLyrics ? Theme.Theme.primary : "transparent"
                                    border.width: 1

                                    HoverHandler { id: lyricsHover }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰎆"
                                        color: playerCard.showLyrics ? Theme.Theme.primary : Theme.Theme.text
                                        font.pixelSize: Theme.Theme.fontSizeLarge + 2
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: playerCard.showLyrics = !playerCard.showLyrics
                                    }
                                }

                                Item { Layout.fillWidth: true }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: Theme.Theme.border
                        visible: playerCard.showLyrics
                    }

                    Item {
                        id: lyricsArea
                        Layout.fillWidth: true
                        Layout.preferredHeight: 240
                        visible: playerCard.showLyrics
                        clip: true

                        property bool isActiveLyrics: Services.LyricsService.activePlayer && Services.LyricsService.activePlayer.identity === playerCard.modelData.identity

                        onVisibleChanged: {
                            if (visible) {
                                Services.LyricsService.activePlayer = playerCard.modelData;
                            } else if (Services.LyricsService.activePlayer && Services.LyricsService.activePlayer.identity === playerCard.modelData.identity) {
                                Services.LyricsService.activePlayer = null;
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "Loading lyrics..."
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            visible: lyricsArea.isActiveLyrics && Services.LyricsService.isLoading
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "No lyrics found"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            visible: lyricsArea.isActiveLyrics && !Services.LyricsService.isLoading && Services.LyricsService.failed
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "Play a track to view lyrics"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            visible: !lyricsArea.isActiveLyrics
                        }

                        ListView {
                            id: lyricsListView
                            anchors.fill: parent
                            model: lyricsArea.isActiveLyrics && Services.LyricsService.hasSynced ? Services.LyricsService.lyricsLines : []
                            visible: lyricsArea.isActiveLyrics && !Services.LyricsService.isLoading && Services.LyricsService.hasSynced
                            clip: true

                            delegate: Item {
                                width: lyricsListView.width
                                height: lyricText.implicitHeight + 12

                                Text {
                                    id: lyricText
                                    text: modelData.text
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.Wrap
                                    color: index === Services.LyricsService.currentLineIndex 
                                        ? Theme.Theme.primary 
                                        : Theme.Theme.textMuted
                                    font.pixelSize: index === Services.LyricsService.currentLineIndex 
                                        ? Theme.Theme.fontSizeHeader 
                                        : Theme.Theme.fontSizeMedium
                                    font.bold: index === Services.LyricsService.currentLineIndex
                                    opacity: index === Services.LyricsService.currentLineIndex ? 1.0 : 0.6

                                    Behavior on color { ColorAnimation { duration: 150 } }
                                    Behavior on font.pixelSize { NumberAnimation { duration: 150 } }
                                    Behavior on opacity { NumberAnimation { duration: 150 } }
                                }
                            }

                            highlightFollowsCurrentItem: true
                            preferredHighlightBegin: parent.height / 2 - 20
                            preferredHighlightEnd: parent.height / 2 + 20
                            highlightRangeMode: ListView.ApplyRange

                            currentIndex: Services.LyricsService.currentLineIndex

                            Behavior on currentIndex {
                                NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                            }
                        }

                        ScrollView {
                            anchors.fill: parent
                            visible: lyricsArea.isActiveLyrics && !Services.LyricsService.isLoading && !Services.LyricsService.failed && !Services.LyricsService.hasSynced
                            clip: true

                            Text {
                                text: Services.LyricsService.plainLyrics
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.Wrap
                                color: Theme.Theme.textSecondary
                                font.pixelSize: Theme.Theme.fontSizeMedium
                                lineHeight: 1.4
                            }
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
