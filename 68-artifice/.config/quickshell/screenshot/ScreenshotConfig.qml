pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: config

    property int mosaicFactor: 14
    property int blurRadius: 64
    property real zoomFactor: 2.0
    property bool copyToDisk: false
    property bool copyOnSave: false

    /**
     * Per-tool drawing style, keyed by tool id: { color, width, filled }.
     * Serialised alongside other settings so a chosen colour/width/fill
     * survives a shell restart.
     */
    property var toolStyle: ({})

    signal loaded()

    readonly property string dir: (Quickshell.env("XDG_DATA_HOME")
        || (Quickshell.env("HOME") + "/.local/share")) + "/quickshell"
    readonly property string path: dir + "/screenshot.json"

    property bool dirReady: false
    property bool savePending: false

    function save() {
        if (!config.dirReady) {
            config.savePending = true;
            mkdir.running = true;
            return;
        }
        flush();
    }

    function flush() {
        store.setText(JSON.stringify({
            mosaicFactor: config.mosaicFactor,
            blurRadius:   config.blurRadius,
            zoomFactor:   config.zoomFactor,
            copyToDisk:   config.copyToDisk,
            copyOnSave:   config.copyOnSave,
            toolStyle:    config.toolStyle
        }, null, 2));
    }

    FileView {
        id: store
        path: config.path
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                var c = JSON.parse(text());
                if (typeof c.mosaicFactor === "number") config.mosaicFactor = c.mosaicFactor;
                if (typeof c.blurRadius   === "number") config.blurRadius   = c.blurRadius;
                if (typeof c.zoomFactor   === "number") config.zoomFactor   = c.zoomFactor;
                if (typeof c.copyToDisk   === "boolean") config.copyToDisk  = c.copyToDisk;
                if (typeof c.copyOnSave   === "boolean") config.copyOnSave  = c.copyOnSave;
                if (c.toolStyle && typeof c.toolStyle === "object") config.toolStyle = c.toolStyle;
            } catch (e) {
                console.log("[Screenshot] config parse failed, using defaults:", e);
            }
            config.loaded();
        }
        onLoadFailed: (error) => {
            if (error === FileViewError.FileNotFound) config.save();
            config.loaded();
        }
        onSaveFailed: (err) => console.log("[Screenshot] config write failed:", err)
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", config.dir]
        onExited: {
            config.dirReady = true;
            if (config.savePending) { config.savePending = false; config.flush(); }
        }
    }

    Component.onCompleted: mkdir.running = true
}
