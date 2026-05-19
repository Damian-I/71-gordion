import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property bool ethernetConnected: SystemService.networkData ? !!SystemService.networkData.ethernet_connected : false
    property bool wifiConnected: SystemService.networkData ? !!SystemService.networkData.wifi_connected : false
    property bool vpnConnected: SystemService.networkData ? !!SystemService.networkData.vpn_connected : false
    property bool piaRunning: SystemService.networkData ? !!SystemService.networkData.pia_running : false
    property int wifiSignal: SystemService.networkData ? (SystemService.networkData.wifi_signal || 0) : 0
    property string activeInterface: SystemService.networkData ? (SystemService.networkData.active_interface || "N/A") : "N/A"
    property string ipv4: SystemService.networkData ? (SystemService.networkData.ipv4 || "N/A") : "N/A"

    property double downloadSpeed: SystemService.networkData ? (SystemService.networkData.download_speed || 0) : 0
    property double uploadSpeed: SystemService.networkData ? (SystemService.networkData.upload_speed || 0) : 0

    property var downloadHistory: []
    property var uploadHistory: []

    onDownloadSpeedChanged: {
        let hist = downloadHistory.slice();
        hist.push(downloadSpeed);
        if (hist.length > 30) hist.shift();
        downloadHistory = hist;
    }

    onUploadSpeedChanged: {
        let hist = uploadHistory.slice();
        hist.push(uploadSpeed);
        if (hist.length > 30) hist.shift();
        uploadHistory = hist;
    }

    property bool activeTracking: false // Kept for compatibility, though sysmon provides a steady 2s refresh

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
        // No-op: sysmon updates are continuous, so forced manual refresh is not needed
    }
}
