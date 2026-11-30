import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme as Theme

Column {
    id: category
    width: parent.width
    spacing: Theme.Theme.spacingSmall

    property string title: ""
    property var model: null
    property bool expanded: true
    property bool limitHeight: true
    property bool showHidden: false
    signal toggleShowHidden()

    signal itemVolumeSet(int id, int vol)
    signal itemMuteToggled(int id)
    signal itemSetDefault(string name)
    signal itemHideRequested(string name)
    signal itemUnhideRequested(string name)
    signal itemMoveStream(int id, int currentSinkId, int mouseX, int mouseY)
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()

    Rectangle {
        width: parent.width
        height: Theme.Theme.buttonHeight
        color: "transparent"

        RowLayout {
            anchors.fill: parent
            spacing: Theme.Theme.spacingSmall

            Item {
                Layout.fillHeight: true
                width: rowInner.implicitWidth

                RowLayout {
                    id: rowInner
                    anchors.fill: parent
                    spacing: Theme.Theme.spacingSmall

                    Text {
                        text: category.title
                        color: Theme.Theme.textSecondary
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Text {
                        text: category.expanded ? "󰅀" : "󰅂"
                        color: Theme.Theme.textMuted
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        Layout.alignment: Qt.AlignVCenter
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: category.expanded = !category.expanded
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                width: Theme.Theme.iconButtonSize
                height: Theme.Theme.iconButtonSize
                radius: Theme.Theme.radiusMedium
                color: mouseAreaHidden.containsMouse ? Theme.Theme.surfaceVariant : "transparent"
                Layout.alignment: Qt.AlignVCenter
                visible: category.expanded

                Text {
                    anchors.centerIn: parent
                    text: category.showHidden ? "󰈈" : "󰈉"
                    color: category.showHidden ? Theme.Theme.primary : Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }

                MouseArea {
                    id: mouseAreaHidden
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: category.toggleShowHidden()
                    onEntered: {
                        var globalPos = mouseAreaHidden.mapToItem(null, mouseAreaHidden.width/2, 0);
                        category.requestTooltip(category.showHidden ? "Hide Hidden Devices" : "Show Hidden Devices", globalPos.x, globalPos.y)
                    }
                    onExited: category.hideTooltip()
                }
            }
        }
    }

    ListView {
        width: parent.width
        height: category.expanded ? (category.limitHeight ? Math.min(contentHeight, 260) : contentHeight) : 0
        visible: height > 0
        clip: true
        model: category.model
        spacing: Theme.Theme.spacingSmall

        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

        delegate: AudioDeviceDelegate {
            width: ListView.view.width
            icon: model.icon
            deviceName: model.name || "Unknown Device"
            volume: model.volume
            muted: model.mute
            isDefault: model.isDefault !== undefined ? model.isDefault : false
            sinkId: model.sink !== undefined ? model.sink : -1
            isHidden: model.isHidden !== undefined ? model.isHidden : false

            onVolumeSet: (vol) => category.itemVolumeSet(model.id, vol)
            onMuteToggled: category.itemMuteToggled(model.id)
            onSetDefault: category.itemSetDefault(model.raw_name || model.name)
            onHideRequested: category.itemHideRequested(model.raw_name || model.name)
            onUnhideRequested: category.itemUnhideRequested(model.raw_name || model.name)
            onMoveStream: (mouseX, mouseY) => category.itemMoveStream(model.id, model.sink, mouseX, mouseY)
            onRequestTooltip: (text, x, y) => category.requestTooltip(text, x, y)
            onHideTooltip: category.hideTooltip()
        }

        Rectangle {
            visible: parent.contentHeight > parent.height
            width: Theme.Theme.scrollbarWidth
            height: parent.visibleArea.heightRatio * parent.height
            y: parent.visibleArea.yPosition * parent.height
            color: Theme.Theme.surfaceVariant
            radius: Theme.Theme.scrollbarRadius
            anchors.right: parent.right
            anchors.rightMargin: 2
        }
    }
}
