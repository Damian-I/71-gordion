import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Volume State (from wpctl) ────
    property int volume: 0
    property bool muted: false

    // ──── Device & Stream Models ────
    property alias sinkModel: sinkModelObj
    property alias sourceModel: sourceModelObj
    property alias streamModel: streamModelObj

    ListModel { id: sinkModelObj }
    ListModel { id: sourceModelObj }
    ListModel { id: streamModelObj }

    // ──── Hidden Device Settings ────
    property var hiddenDevices: []
    property bool showHiddenOutputs: false
    property bool showHiddenInputs: false
    property bool showHiddenMixer: false

    // ──── Script Paths ────
    readonly property string managerPath: {
        var p = Qt.resolvedUrl("../scripts/audio_manager.py").toString();
        return p.replace("file://", "");
    }
    readonly property string settingsPath: {
        var p = Qt.resolvedUrl("../scripts/audio_settings.py").toString();
        return p.replace("file://", "");
    }

    // ──── Volume Polling (wpctl get-volume) ────
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: volumeCheckProcess.running = true
    }

    Process {
        id: volumeCheckProcess
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                var parts = data.trim().split(" ");
                if (parts.length >= 2 && parts[0] === "Volume:") {
                    var vol = parseFloat(parts[1]);
                    var newVol = Math.round(vol * 100);
                    if (service.volume !== newVol) service.volume = newVol;
                    var isMuted = data.includes("[MUTED]");
                    if (service.muted !== isMuted) service.muted = isMuted;
                }
            }
        }
    }

    // ──── Audio Monitor (python3 audio_manager.py loop) ────
    Process {
        id: audioMonitorProcess
        command: ["python3", service.managerPath, "loop"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    var state = JSON.parse(data);
                    service.updateModel(sinkModelObj, state.sinks, service.showHiddenOutputs);
                    service.updateModel(sourceModelObj, state.sources, service.showHiddenInputs);
                    service.updateModel(streamModelObj, state.streams, service.showHiddenMixer);
                } catch(e) {
                    console.log("[AudioService] Parse error:", e);
                }
            }
        }
    }

    // ──── Audio Control (pactl commands) ────
    Process {
        id: audioControlProcess
        onExited: volumeCheckProcess.running = true
    }

    // ──── Settings Process ────
    Process {
        id: settingsProcess
        stdout: SplitParser {
            onRead: data => {
                try {
                    var s = JSON.parse(data);
                    service.hiddenDevices = s.hidden || [];
                } catch(e) {}
            }
        }
    }

    // ──── Public API ────

    function adjustVolume(delta) {
        var sign = delta > 0 ? "+" : "-";
        audioControlProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", Math.abs(delta) + "%" + sign];
        audioControlProcess.running = true;
    }

    function toggleMute() {
        audioControlProcess.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"];
        audioControlProcess.running = true;
    }

    function setSinkVolume(id, vol) {
        audioControlProcess.command = ["pactl", "set-sink-volume", id, vol + "%"];
        audioControlProcess.running = true;
    }

    function setSourceVolume(id, vol) {
        audioControlProcess.command = ["pactl", "set-source-volume", id, vol + "%"];
        audioControlProcess.running = true;
    }

    function setStreamVolume(id, vol) {
        audioControlProcess.command = ["pactl", "set-sink-input-volume", id, vol + "%"];
        audioControlProcess.running = true;
    }

    function toggleSinkMute(id) {
        audioControlProcess.command = ["pactl", "set-sink-mute", id, "toggle"];
        audioControlProcess.running = true;
    }

    function setDefaultSink(name) {
        audioControlProcess.command = ["pactl", "set-default-sink", name];
        audioControlProcess.running = true;
    }

    function setDefaultSource(name) {
        audioControlProcess.command = ["pactl", "set-default-source", name];
        audioControlProcess.running = true;
    }

    function moveStreamToSink(streamId, sinkId) {
        audioControlProcess.command = ["pactl", "move-sink-input", streamId, sinkId];
        audioControlProcess.running = true;
    }

    function hideDevice(name) {
        settingsProcess.command = ["python3", service.settingsPath, "hide", name];
        settingsProcess.running = true;
    }

    function unhideDevice(name) {
        settingsProcess.command = ["python3", service.settingsPath, "unhide", name];
        settingsProcess.running = true;
    }

    // ──── Model Update Helper ────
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
            var isHidden = service.hiddenDevices.indexOf(item.raw_name || item.name) !== -1;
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

    // ──── Init ────
    Component.onCompleted: {
        volumeCheckProcess.running = true;
        settingsProcess.command = ["python3", service.settingsPath];
        settingsProcess.running = true;
    }
}
