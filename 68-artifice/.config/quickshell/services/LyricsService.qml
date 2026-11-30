import QtQuick
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.theme as Theme

pragma Singleton

Item {
    id: service

    // ──── Public Properties ────
    property var activePlayer: null


    property var lyricsLines: []
    property string plainLyrics: ""
    property bool hasSynced: false
    property bool isLoading: false
    property bool failed: false

    property real livePosition: 0

    property int currentLineIndex: {
        if (!hasSynced || lyricsLines.length === 0) return -1;
        var posMs = livePosition * 1000;
        var idx = 0;
        while (idx < lyricsLines.length && lyricsLines[idx].timeMs <= posMs) {
            idx++;
        }
        return Math.max(0, idx - 1);
    }

    // ──── Public API ────
    function fetchLyrics(artist, title) {
        if (!artist || !title) {
            service.lyricsLines = [];
            service.plainLyrics = "";
            service.hasSynced = false;
            service.isLoading = false;
            service.failed = true;
            return;
        }

        service.isLoading = true;
        service.failed = false;
        service.lyricsLines = [];
        service.plainLyrics = "";
        service.hasSynced = false;

        lyricsProcess.command = ["qs-tools", "lyrics", "--artist", artist, "--title", title];
        lyricsProcess.running = true;
    }

    // ──── Internal Logic ────
    Process {
        id: lyricsProcess
        stdout: SplitParser {
            onRead: data => {
                service.parseLyricsResponse(data);
            }
        }
    }

    function parseLyricsResponse(data) {
        service.isLoading = false;
        try {
            var res = JSON.parse(data);
            if (res.error) {
                console.log("[LyricsService] Failed to find lyrics:", res.error);
                service.failed = true;
                return;
            }

            if (res.syncedLyrics) {
                service.lyricsLines = parseLrc(res.syncedLyrics);
                service.hasSynced = service.lyricsLines.length > 0;
            }

            if (res.plainLyrics) {
                service.plainLyrics = res.plainLyrics;
            }

            if (!service.hasSynced && !service.plainLyrics) {
                service.failed = true;
            }
        } catch (e) {
            console.log("[LyricsService] Error parsing lyric json:", e);
            service.failed = true;
        }
    }

    function parseLrc(lrcText) {
        var lines = lrcText.split('\n');
        var parsed = [];
        var regex = /^\[(\d+):(\d+)(?:\.(\d+))?\](.*)/;

        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim();
            if (!line) continue;
            var match = line.match(regex);
            if (match) {
                var min = parseInt(match[1], 10);
                var sec = parseInt(match[2], 10);
                var ms = 0;
                if (match[3]) {
                    var msStr = match[3];
                    if (msStr.length === 2) {
                        ms = parseInt(msStr, 10) * 10;
                    } else if (msStr.length === 3) {
                        ms = parseInt(msStr, 10);
                    } else {
                        ms = parseInt(msStr.substring(0, 3), 10);
                    }
                }
                var timeMs = (min * 60 + sec) * 1000 + ms;
                var text = match[4].trim();
                parsed.push({ "timeMs": timeMs, "text": text });
            }
        }

        parsed.sort(function(a, b) { return a.timeMs - b.timeMs; });
        return parsed;
    }

    // ──── Active Player Tracker ────
    Connections {
        target: service.activePlayer
        enabled: service.activePlayer !== null

        function onPositionChanged() {
            service.livePosition = service.activePlayer.position;
        }

        function onTrackTitleChanged() {
            service.livePosition = 0;
            if (service.activePlayer) {
                service.fetchLyrics(service.activePlayer.trackArtist, service.activePlayer.trackTitle);
            }
        }
    }

    onActivePlayerChanged: {
        if (activePlayer) {
            service.livePosition = activePlayer.position;
            service.fetchLyrics(activePlayer.trackArtist, activePlayer.trackTitle);
        } else {
            service.lyricsLines = [];
            service.plainLyrics = "";
            service.hasSynced = false;
        }
    }

    // ──── Interpolation for smooth timestamps ────
    Timer {
        id: interpolationTimer
        interval: 100
        running: service.activePlayer !== null && service.activePlayer.isPlaying
        repeat: true
        onTriggered: {
            service.livePosition += 0.1;
        }
    }
}
