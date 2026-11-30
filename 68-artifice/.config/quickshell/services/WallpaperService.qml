import QtQuick
import Quickshell.Io
import qs.theme as Theme

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property string currentWallpaper: ""
    property bool shuffleEnabled: false
    property int shuffleInterval: 15
    property var wallpaperList: []
    property string transitionType: "fade"
    property bool transitionShuffle: false
    property string activeTransitionType: "fade"


    // ──── Public API ────
    function setWallpaper(path) {
        if (service.transitionShuffle) {
            var transitions = ["fade", "circle-reveal"];
            var randomIndex = Math.floor(Math.random() * transitions.length);
            service.activeTransitionType = transitions[randomIndex];
            console.log("[WallpaperService] Transition Shuffle: Picked random animation:", service.activeTransitionType);
        } else {
            service.activeTransitionType = service.transitionType;
        }

        setWallpaperProcess.command = ["qs-tools", "wallpaper", "set", path];
        setWallpaperProcess.running = true;
        service.currentWallpaper = path;
    }

    function setShuffle(enabled) {
        if (enabled !== service.shuffleEnabled) {
            service.shuffleEnabled = enabled;
            saveConfigProcess.command = ["qs-tools", "wallpaper", "config", "--set-shuffle", enabled ? "true" : "false"];
            saveConfigProcess.running = true;
        }
    }

    function setShuffleInterval(interval) {
        if (interval !== service.shuffleInterval) {
            service.shuffleInterval = interval;
            saveConfigProcess.command = ["qs-tools", "wallpaper", "config", "--set-interval", String(interval)];
            saveConfigProcess.running = true;
        }
    }

    function setTransitionType(type) {
        if (type !== service.transitionType) {
            service.transitionType = type;
            if (!service.transitionShuffle) {
                service.activeTransitionType = type;
            }
            saveConfigProcess.command = ["qs-tools", "wallpaper", "config", "--set-transition", type];
            saveConfigProcess.running = true;
        }
    }

    function setTransitionShuffle(enabled) {
        if (enabled !== service.transitionShuffle) {
            service.transitionShuffle = enabled;
            if (!enabled) {
                service.activeTransitionType = service.transitionType;
            }
            saveConfigProcess.command = ["qs-tools", "wallpaper", "config", "--set-transition-shuffle", enabled ? "true" : "false"];
            saveConfigProcess.running = true;
        }
    }

    function refreshWallpapers() {
        console.log("[WallpaperService] Refreshing wallpaper list...");
        loadWallpapersProcess.running = false;
        loadWallpapersProcess.running = true;
    }

    // ──── Shuffle Timer ────
    Timer {
        id: shuffleTimer
        interval: service.shuffleInterval * 60 * 1000
        running: service.shuffleEnabled
        repeat: true
        triggeredOnStart: false
        onTriggered: {
            if (service.wallpaperList.length > 0) {
                var randomIndex = Math.floor(Math.random() * service.wallpaperList.length);
                var randomWallpaper = service.wallpaperList[randomIndex];
                service.setWallpaper(randomWallpaper);
                console.log("[WallpaperService] Shuffle: Set random wallpaper:", randomWallpaper);
            } else {
                service.refreshWallpapers();
            }
        }
    }

    // ──── Processes ────
    Process {
        id: wallpaperInitProcess
        command: ["qs-tools", "wallpaper", "get"]
        stdout: SplitParser {
            onRead: data => {
                var path = data.trim();
                if (path) service.currentWallpaper = path;
            }
        }
    }

    Process {
        id: loadConfigProcess
        command: ["qs-tools", "wallpaper", "config", "--get"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var config = JSON.parse(data);
                    service.shuffleEnabled = config.shuffle;
                    service.shuffleInterval = config.shuffle_interval;
                    service.transitionType = config.transition_type || "fade";
                    service.transitionShuffle = config.transition_shuffle || false;
                    service.activeTransitionType = service.transitionType;
                } catch(e) {
                    console.log("[WallpaperService] Error parsing config:", e);
                }
            }
        }
    }

    Process {
        id: loadWallpapersProcess
        command: ["qs-tools", "wallpaper", "list"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    service.wallpaperList = JSON.parse(data);
                } catch(e) {
                    console.log("[WallpaperService] Error parsing wallpaper list:", e);
                }
            }
        }
    }

    Process {
        id: setWallpaperProcess
        onExited: {
            console.log("[WallpaperService] Wallpaper set, reloading theme colors...");
            Theme.Theme.reloadTheme();
        }
    }

    Process {
        id: saveConfigProcess
    }

    // ──── Init ────
    Component.onCompleted: {
        loadConfigProcess.running = true;
        loadWallpapersProcess.running = true;
        wallpaperInitProcess.running = true;
    }
}
