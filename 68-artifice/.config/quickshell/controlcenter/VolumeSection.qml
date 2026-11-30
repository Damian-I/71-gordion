import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

ColumnLayout {
    id: root

    Layout.fillWidth: true
    spacing: Theme.Theme.spacingSmall

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.Theme.spacingSmall

        Text {
            text: Services.AudioService.muted ? "󰝟" : (Services.AudioService.volume > 50 ? "󰕾" : "󰖀")
            color: Services.AudioService.muted ? Theme.Theme.textMuted : Theme.Theme.primary
            font.pixelSize: Theme.Theme.iconFontSize
            font.family: "Symbols Nerd Font"
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Services.AudioService.toggleMute()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 6
            radius: 3
            color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)

            Rectangle {
                width: parent.width * Math.min(Services.AudioService.volume / 100, 1.0)
                height: parent.height
                radius: 3
                color: Services.AudioService.muted ? Theme.Theme.textMuted : Theme.Theme.primary

                Behavior on width { NumberAnimation { duration: 80 } }
            }

            MouseArea {
                id: sliderMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: function(mouse) {
                    var percent = Math.round((mouse.x / width) * 100);
                    Services.AudioService.setVolume(Math.max(0, Math.min(100, percent)));
                }
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        var percent = Math.round((mouse.x / width) * 100);
                        Services.AudioService.setVolume(Math.max(0, Math.min(100, percent)));
                    }
                }
            }
        }

        Text {
            Layout.preferredWidth: 36
            text: Services.AudioService.volume + "%"
            color: Services.AudioService.muted ? Theme.Theme.textMuted : Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeSmall
            font.bold: true
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
        }
    }

    Text {
        Layout.fillWidth: true
        visible: sinkName.length > 0
        text: sinkName
        color: Theme.Theme.textMuted
        font.pixelSize: Theme.Theme.fontSizeSmall
        elide: Text.ElideRight

        property string sinkName: {
            for (var i = 0; i < Services.AudioService.sinkModel.count; i++) {
                var sink = Services.AudioService.sinkModel.get(i);
                if (sink.isDefault) return sink.name || "";
            }
            return "";
        }
    }
}
