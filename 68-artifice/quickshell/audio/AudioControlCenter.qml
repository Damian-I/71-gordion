import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: audioControlCenter

    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-audio-control"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: audioControlCenter.visible = false
        z: -1
    }

    function showMoveMenu(streamId, currentSinkId, globalX, globalY) {
        var localPos = centerRect.mapFromItem(null, globalX, globalY);
        var targetX = localPos.x - 200;
        var targetY = localPos.y + 10;
        streamMoveMenu.x = Math.min(Math.max(0, targetX), centerRect.width - 250);
        streamMoveMenu.y = Math.min(Math.max(0, targetY), centerRect.height - streamMoveMenu.height);
        streamMoveMenu.targetStreamId = streamId;
        streamMoveMenu.currentSinkId = currentSinkId;
        streamMoveMenu.visible = true;
    }

    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.panelWidth
        height: Theme.Theme.panelHeight

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        StreamMoveMenu {
            id: streamMoveMenu
            visible: false
            model: Services.AudioService.sinkModel
            onSinkSelected: (streamId, sinkId) => Services.AudioService.moveStreamToSink(streamId, sinkId)
            onCloseRequested: visible = false
        }

        MouseArea {
            anchors.fill: parent
            visible: streamMoveMenu.visible
            z: 99
            onClicked: streamMoveMenu.visible = false
        }

        Flickable {
            id: contentFlickable
            anchors.fill: parent
            anchors.margins: 1
            contentHeight: contentColumn.height + Theme.Theme.spacingLarge * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: contentColumn
                width: parent.width - Theme.Theme.spacingLarge * 2
                x: Theme.Theme.spacingLarge
                y: Theme.Theme.spacingLarge
                spacing: Theme.Theme.spacingLarge

                Text {
                    text: "Audio Control"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeHeader
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }

                AudioCategory {
                    title: "Output"
                    model: Services.AudioService.sinkModel
                    visible: Services.AudioService.sinkModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: Services.AudioService.showHiddenOutputs
                    onToggleShowHidden: Services.AudioService.showHiddenOutputs = !Services.AudioService.showHiddenOutputs
                    onItemHideRequested: (name) => Services.AudioService.hideDevice(name)
                    onItemUnhideRequested: (name) => Services.AudioService.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => Services.AudioService.setSinkVolume(id, vol)
                    onItemMuteToggled: (id) => Services.AudioService.toggleSinkMute(id)
                    onItemSetDefault: (name) => Services.AudioService.setDefaultSink(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }

                AudioCategory {
                    title: "Input"
                    model: Services.AudioService.sourceModel
                    visible: Services.AudioService.sourceModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: Services.AudioService.showHiddenInputs
                    onToggleShowHidden: Services.AudioService.showHiddenInputs = !Services.AudioService.showHiddenInputs
                    onItemHideRequested: (name) => Services.AudioService.hideDevice(name)
                    onItemUnhideRequested: (name) => Services.AudioService.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => Services.AudioService.setSourceVolume(id, vol)
                    onItemSetDefault: (name) => Services.AudioService.setDefaultSource(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }

                AudioCategory {
                    title: "Mixer"
                    model: Services.AudioService.streamModel
                    visible: Services.AudioService.streamModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: Services.AudioService.showHiddenMixer
                    onToggleShowHidden: Services.AudioService.showHiddenMixer = !Services.AudioService.showHiddenMixer
                    onItemHideRequested: (name) => Services.AudioService.hideDevice(name)
                    onItemUnhideRequested: (name) => Services.AudioService.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => Services.AudioService.setStreamVolume(id, vol)
                    onItemMoveStream: (id, sinkId, mouseX, mouseY) => audioControlCenter.showMoveMenu(id, sinkId, mouseX, mouseY)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }
            }

            Rectangle {
                visible: contentFlickable.contentHeight > contentFlickable.height
                width: 4
                height: Math.max(20, contentFlickable.visibleArea.heightRatio * contentFlickable.height)
                y: contentFlickable.visibleArea.yPosition * contentFlickable.height
                color: Theme.Theme.surfaceVariant
                radius: Theme.Theme.radiusTiny
                anchors.right: parent.right
                anchors.rightMargin: 4
            }
        }

        Rectangle {
            id: sharedTooltip
            visible: false
            color: Theme.Theme.text
            height: 24
            width: tooltipText.contentWidth + 16
            radius: Theme.Theme.radiusSmall
            z: 200

            Text {
                id: tooltipText
                anchors.centerIn: parent
                color: Theme.Theme.background
                font.pixelSize: Theme.Theme.fontSizeNormal
            }
        }
    }

    function showTooltip(text, globalX, globalY) {
        tooltipText.text = text;
        var localPos = centerRect.mapFromItem(null, globalX, globalY);
        var tx = localPos.x - sharedTooltip.width / 2;
        var ty = localPos.y - sharedTooltip.height - 8;
        if (ty < 0) ty = localPos.y + 20;
        tx = Math.max(Theme.Theme.spacingSmall, Math.min(tx, centerRect.width - sharedTooltip.width - Theme.Theme.spacingSmall));
        sharedTooltip.x = tx;
        sharedTooltip.y = ty;
        sharedTooltip.visible = true;
    }

    function hideTooltip() {
        sharedTooltip.visible = false;
    }
}
