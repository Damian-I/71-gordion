import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── Public State ────
    property bool ethernetConnected: SystemService.networkData ? !!SystemService.networkData.ethernet_connected : false
    property bool wifiConnected: SystemService.networkData ? !!SystemService.networkData.wifi_connected : false
    property string wifiSsid: SystemService.networkData ? (SystemService.networkData.wifi_ssid || "") : ""
    property bool vpnConnected: SystemService.networkData ? !!SystemService.networkData.vpn_connected : false
    property bool piaRunning: SystemService.networkData ? !!SystemService.networkData.pia_running : false
    property int wifiSignal: SystemService.networkData ? (SystemService.networkData.wifi_signal || 0) : 0
    property string activeInterface: SystemService.networkData ? (SystemService.networkData.active_interface || "N/A") : "N/A"
    property string ipv4: SystemService.networkData ? (SystemService.networkData.ipv4 || "N/A") : "N/A"

    property double downloadSpeed: SystemService.networkData ? (SystemService.networkData.download_speed || 0) : 0
    property double uploadSpeed: SystemService.networkData ? (SystemService.networkData.upload_speed || 0) : 0

    property var downloadHistory: []
    property var uploadHistory: []

    property var wifiList: []
    property bool wifiScanning: false
    property bool wifiConnecting: false
    property string wifiConnectError: ""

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

    // Wi-Fi processes
    Process {
        id: wifiListProcess
        command: ["qs-tools", "wifi", "list"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var parsed = JSON.parse(data.trim());
                    if (Array.isArray(parsed)) {
                        service.wifiList = parsed;
                    }
                } catch (e) {
                    console.error("[NetworkService] Error parsing wifi list: " + e);
                }
            }
        }
    }

    Process {
        id: wifiScanProcess
        command: ["qs-tools", "wifi", "scan"]
        onExited: {
            service.wifiScanning = false;
            wifiListProcess.running = true;
        }
    }

    Process {
        id: wifiConnectProcess
        stdout: SplitParser {
            onRead: data => {
                try {
                    var result = JSON.parse(data.trim());
                    if (!result.success) {
                        service.wifiConnectError = result.error || "Unknown error";
                    } else {
                        service.wifiConnectError = "";
                    }
                } catch (e) {}
            }
        }
        onExited: {
            service.wifiConnecting = false;
            if (service.wifiConnectError === "") {
                service.scanWifi();
            }
        }
    }

    Process {
        id: wifiDisconnectProcess
        command: ["qs-tools", "wifi", "disconnect"]
        onExited: {
            service.scanWifi();
        }
    }

    Process {
        id: wifiForgetProcess
        onExited: {
            service.scanWifi();
        }
    }

    // ──── Public API ────
    function scanWifi() {
        if (service.wifiScanning) return;
        service.wifiScanning = true;
        wifiScanProcess.running = true;
    }

    function connectWifi(ssid, passphrase) {
        service.wifiConnecting = true;
        service.wifiConnectError = "";
        let cmd = ["qs-tools", "wifi", "connect", ssid];
        if (passphrase) {
            cmd.push(passphrase);
        }
        wifiConnectProcess.command = cmd;
        wifiConnectProcess.running = true;
    }

    function disconnectWifi() {
        wifiDisconnectProcess.running = true;
    }

    function forgetWifi(ssid) {
        if (wifiConnectProcess.running) return;
        wifiForgetProcess.command = ["qs-tools", "wifi", "forget", ssid];
        wifiForgetProcess.running = true;
    }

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
