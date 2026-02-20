import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property bool ethernetConnected: false
    property bool wifiConnected: false
    property bool vpnConnected: false
    property bool piaRunning: false
    property int wifiSignal: 0
    property string activeInterface: "N/A"
    property string ipv4: "N/A"

    property double downloadSpeed: 0 // bytes/sec
    property double uploadSpeed: 0   // bytes/sec

    property bool activeTracking: false // Toggle for high-frequency speed check

    // ──── Internal State ────
    property var _lastStats: ({})

    // ──── Processes ────

    // Ethernet check
    Process {
        id: ethCheck
        command: ["sh", "-c", "grep -q up /sys/class/net/enp*/operstate 2>/dev/null && echo up || echo down"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (service.ethernetConnected !== connected) service.ethernetConnected = connected;
            }
        }
    }

    // WiFi check
    Process {
        id: wifiCheck
        command: ["sh", "-c", "cat /sys/class/net/wlan0/operstate 2>/dev/null || echo down"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (service.wifiConnected !== connected) service.wifiConnected = connected;
                if (connected) wifiSignalCheck.running = true;
                else service.wifiSignal = 0;
            }
        }
    }

    // WiFi signal strength
    Process {
        id: wifiSignalCheck
        command: ["cat", "/proc/net/wireless"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split('\n');
                for (let line of lines) {
                    if (line.includes("wlan0:")) {
                        const parts = line.trim().split(/\s+/);
                        let qualityStr = parts[2];
                        if (qualityStr) {
                            qualityStr = qualityStr.replace('.', '');
                            let quality = parseInt(qualityStr);
                            if (!isNaN(quality)) {
                                let percent = Math.min(100, Math.round((quality / 70.0) * 100));
                                service.wifiSignal = percent;
                            }
                        }
                    }
                }
            }
        }
    }

    // VPN check
    Process {
        id: vpnCheck
        command: ["sh", "-c", "grep -q 'tun\\|wg\\|pia' /proc/net/dev && echo up || echo down"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (service.vpnConnected !== connected) service.vpnConnected = connected;
            }
        }
    }

    // PIA running check
    Process {
        id: piaCheck
        command: ["sh", "-c", "pgrep -x pia-client > /dev/null && echo running || echo stopped"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => { service.piaRunning = data.trim() === 'running'; }
        }
    }

    // Active Interface and IPv4
    Process {
        id: ipCheck
        command: ["sh", "-c", "ip -4 route show default | awk '{print $5}' | head -n1"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const iface = data.trim();
                if (iface) {
                    service.activeInterface = iface;
                    ipv4Check.command = ["sh", "-c", `ip -4 addr show ${iface} | grep 'inet ' | awk '{print $2}' | cut -d/ -f1`];
                    ipv4Check.running = true;
                }
            }
        }
    }

    Process {
        id: ipv4Check
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const ip = data.trim();
                if (ip) service.ipv4 = ip;
            }
        }
    }

    // Speed Tracking
    Process {
        id: speedCheck
        command: ["cat", "/proc/net/dev"]
        onExited: (code, status) => { if (code === 0) running = false; }
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split('\n');
                const now = Date.now();
                
                for (let line of lines) {
                    if (line.includes(service.activeInterface + ":")) {
                        const parts = line.trim().split(/\s+/);
                        const rx = parseInt(parts[1]);
                        const tx = parseInt(parts[9]);

                        if (service._lastStats.rx !== undefined) {
                            const dt = (now - service._lastStats.time) / 1000;
                            if (dt > 0) {
                                service.downloadSpeed = (rx - service._lastStats.rx) / dt;
                                service.uploadSpeed = (tx - service._lastStats.tx) / dt;
                            }
                        }

                        service._lastStats = { rx: rx, tx: tx, time: now };
                        break;
                    }
                }
            }
        }
    }

    // VPN control
    Process { id: vpnToggle }

    // ──── Public API ────
    function toggleVpn() {
        if (!service.piaRunning) {
            vpnToggle.command = ["sh", "-c", "nohup /opt/piavpn/bin/pia-client --quiet > /dev/null 2>&1 &"];
        } else {
            if (service.vpnConnected) {
                vpnToggle.command = ["piactl", "disconnect"];
            } else {
                vpnToggle.command = ["piactl", "connect"];
            }
        }
        vpnToggle.running = true;
    }

    function refresh() {
        ethCheck.running = true;
        wifiCheck.running = true;
        vpnCheck.running = true;
        piaCheck.running = true;
        ipCheck.running = true;
        if (service.activeTracking) speedCheck.running = true;
    }

    // ──── Polling ────
    Timer {
        id: pollTimer
        interval: service.activeTracking ? 1000 : 5000
        running: true
        repeat: true
        onTriggered: service.refresh()
    }

    // ──── Init ────
    Component.onCompleted: service.refresh()
}
