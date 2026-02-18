import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme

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

    ListModel { id: sinkModel }
    ListModel { id: sourceModel }
    ListModel { id: streamModel }

    property string managerPath: Qt.resolvedUrl("../scripts/audio_manager.py").toString().replace("file://", "")
    property string settingsPath: Qt.resolvedUrl("../scripts/audio_settings.py").toString().replace("file://", "")

    property var hiddenDevices: []
    property bool showHiddenOutputs: false
    property bool showHiddenInputs: false
    property bool showHiddenMixer: false

    Process {
        id: settingsProcess
        function load() {
            command = ["python3", settingsPath];
            running = true;
        }
        function hide(name) {
            command = ["python3", settingsPath, "hide", name];
            running = true;
        }
        function unhide(name) {
            command = ["python3", settingsPath, "unhide", name];
            running = true;
        }

        stdout: SplitParser {
            onRead: data => {
                try {
                    var s = JSON.parse(data);
                    audioControlCenter.hiddenDevices = s.hidden || [];
                } catch(e) {}
            }
        }
    }

    Component.onCompleted: settingsProcess.load()

    Process {
        id: audioMonitor
        command: ["python3", managerPath, "loop"]
        running: true

        stdout: SplitParser {
            onRead: data => {
                try {
                    var state = JSON.parse(data);
                    updateModel(sinkModel, state.sinks, audioControlCenter.showHiddenOutputs);
                    updateModel(sourceModel, state.sources, audioControlCenter.showHiddenInputs);
                    updateModel(streamModel, state.streams, audioControlCenter.showHiddenMixer);
                } catch(e) {
                    console.log("Audio parse error: " + e);
                }
            }
        }
    }

    Process { id: audioControl }

    function updateModel(model, newData, showHidden) {
        if (!newData) return;

        newData.sort((a, b) => {
            var aDef = a.isDefault || false;
            var bDef = b.isDefault || false;
            if (aDef && !bDef) return -1;
            if (!aDef && bDef) return 1;
            return 0;
        });

        var filteredData = [];
        var processedIds = {};
        for (var i = 0; i < newData.length; i++) {
            var item = newData[i];
            var isHidden = audioControlCenter.hiddenDevices.indexOf(item.raw_name || item.name) !== -1;
            item.isHidden = isHidden;
            if (!isHidden || showHidden) {
                filteredData.push(item);
                processedIds[item.id] = true;
            }
        }

        for (var i = 0; i < filteredData.length; i++) {
            var item = filteredData[i];
            var id = item.id;
            var foundIdx = -1;
            for (var j = i; j < model.count; j++) {
                if (model.get(j).id === id) { foundIdx = j; break; }
            }
            if (foundIdx === -1) {
                for (var j = 0; j < i; j++) {
                    if (model.get(j).id === id) { foundIdx = j; break; }
                }
            }
            if (foundIdx !== -1) {
                model.set(foundIdx, item);
                if (foundIdx !== i) model.move(foundIdx, i, 1);
            } else {
                model.insert(i, item);
            }
        }

        for (var i = model.count - 1; i >= 0; i--) {
            var itemId = model.get(i).id;
            if (!processedIds.hasOwnProperty(itemId)) model.remove(i);
        }
    }

    function setSinkVolume(id, vol) {
        audioControl.command = ["pactl", "set-sink-volume", id, vol + "%"];
        audioControl.running = true;
    }
    function setSourceVolume(id, vol) {
        audioControl.command = ["pactl", "set-source-volume", id, vol + "%"];
        audioControl.running = true;
    }
    function setStreamVolume(id, vol) {
        audioControl.command = ["pactl", "set-sink-input-volume", id, vol + "%"];
        audioControl.running = true;
    }
    function toggleSinkMute(id) {
        audioControl.command = ["pactl", "set-sink-mute", id, "toggle"];
        audioControl.running = true;
    }
    function setDefaultSink(name) {
        audioControl.command = ["pactl", "set-default-sink", name];
        audioControl.running = true;
    }
    function setDefaultSource(name) {
        audioControl.command = ["pactl", "set-default-source", name];
        audioControl.running = true;
    }
    function hideDevice(name) { settingsProcess.hide(name); }
    function unhideDevice(name) { settingsProcess.unhide(name); }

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

    function moveStreamToSink(streamId, sinkId) {
        audioControl.command = ["pactl", "move-sink-input", streamId, sinkId];
        audioControl.running = true;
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
            model: sinkModel
            onSinkSelected: (streamId, sinkId) => audioControlCenter.moveStreamToSink(streamId, sinkId)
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
                    model: sinkModel
                    visible: sinkModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: audioControlCenter.showHiddenOutputs
                    onToggleShowHidden: audioControlCenter.showHiddenOutputs = !audioControlCenter.showHiddenOutputs
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => audioControlCenter.setSinkVolume(id, vol)
                    onItemMuteToggled: (id) => audioControlCenter.toggleSinkMute(id)
                    onItemSetDefault: (name) => audioControlCenter.setDefaultSink(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }

                AudioCategory {
                    title: "Input"
                    model: sourceModel
                    visible: sourceModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: audioControlCenter.showHiddenInputs
                    onToggleShowHidden: audioControlCenter.showHiddenInputs = !audioControlCenter.showHiddenInputs
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => audioControlCenter.setSourceVolume(id, vol)
                    onItemSetDefault: (name) => audioControlCenter.setDefaultSource(name)
                    onRequestTooltip: (text, x, y) => audioControlCenter.showTooltip(text, x, y)
                    onHideTooltip: audioControlCenter.hideTooltip()
                }

                AudioCategory {
                    title: "Mixer"
                    model: streamModel
                    visible: streamModel.count > 0
                    expanded: true
                    limitHeight: false
                    showHidden: audioControlCenter.showHiddenMixer
                    onToggleShowHidden: audioControlCenter.showHiddenMixer = !audioControlCenter.showHiddenMixer
                    onItemHideRequested: (name) => audioControlCenter.hideDevice(name)
                    onItemUnhideRequested: (name) => audioControlCenter.unhideDevice(name)
                    onItemVolumeSet: (id, vol) => audioControlCenter.setStreamVolume(id, vol)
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
                radius: 2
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
            radius: 4
            z: 200

            Text {
                id: tooltipText
                anchors.centerIn: parent
                color: Theme.Theme.background
                font.pixelSize: 12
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
