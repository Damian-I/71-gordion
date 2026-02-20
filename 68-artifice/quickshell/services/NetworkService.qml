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
    property string ipInfo: "Loading..."

    // ──── Processes ────

    // Ethernet check
    Process {
        id: ethCheck
        command: ["sh", "-c", "grep -q up /sys/class/net/enp*/operstate 2>/dev/null && echo up || echo down"]
        running: true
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
        running: true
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
        stdout: SplitParser {
            onRead: data => { service.piaRunning = data.trim() === 'running'; }
        }
    }

    // IP Info check
    Process {
        id: ipCheck
        command: ["sh", "-c", "ip -brief -color=never a | grep -v 'lo' | awk '{print $1 \" \" $3}'"]
        stdout: SplitParser {
            onRead: data => { service.ipInfo = data.trim(); }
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
    }

    // ──── Polling ────
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: service.refresh()
    }

    // ──── Init ────
    Component.onCompleted: service.refresh()
}
