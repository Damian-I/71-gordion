import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.theme as Theme

ColumnLayout {
    spacing: 0

    Repeater {
        model: Mpris.players

        Rectangle {
            visible: index === 0
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? Theme.Theme.overviewCardHeight + 10 : 0
            height: Layout.preferredHeight
            radius: Theme.Theme.radiusLarge
            color: npHover.hovered ? Theme.Theme.surfaceVariant : Theme.Theme.surface
            border.color: npHover.hovered ? Theme.Theme.primary : Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            
            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }
            scale: npHover.hovered ? 1.01 : 1.0
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }

            HoverHandler { id: npHover }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.Theme.spacingMedium
                anchors.rightMargin: Theme.Theme.spacingMedium
                spacing: Theme.Theme.spacingMedium

                Rectangle {
                    width: 44
                    height: 44
                    radius: Theme.Theme.radiusMedium
                    color: Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.15)
                    clip: true
                    
                    Image {
                        anchors.fill: parent
                        source: modelData.trackArtUrl ? modelData.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.isPlaying ? "󰐊" : "󰎈"
                        color: modelData.isPlaying ? Theme.Theme.primary : Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeLarge + 4
                        visible: !parent.children[0].visible
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    
                    Text {
                        text: "Now Playing"
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        Layout.fillWidth: true
                    }

                    Text {
                        text: {
                            if (!modelData.trackTitle) return "Unknown media";
                            var t = modelData.trackTitle;
                            if (modelData.trackArtist) t += " — " + modelData.trackArtist;
                            return t;
                        }
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }

    Rectangle {
        visible: Mpris.players.count === 0
        Layout.fillWidth: true
        Layout.preferredHeight: visible ? Theme.Theme.overviewCardHeight + 10 : 0
        height: Layout.preferredHeight
        radius: Theme.Theme.radiusLarge
        color: Theme.Theme.surface
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.Theme.spacingMedium
            anchors.rightMargin: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            Rectangle {
                width: 44
                height: 44
                radius: Theme.Theme.radiusMedium
                color: Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.15)
                
                Text {
                    anchors.centerIn: parent
                    text: "󰎈"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge + 4
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                
                Text {
                    text: "Now Playing"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    Layout.fillWidth: true
                }

                Text {
                    text: "Nothing playing"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    font.bold: true
                    Layout.fillWidth: true
                }
            }
        }
    }
}
