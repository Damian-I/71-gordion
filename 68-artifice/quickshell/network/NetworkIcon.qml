import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.theme as Theme

Rectangle {
    id: networkIcon

    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    ToolTip.visible: mouseArea.containsMouse
    ToolTip.delay: 500
    ToolTip.text: {
        if (!networkIcon.piaRunning) return "Private Internet Access (Right click to open)";
        if (networkIcon.vpnConnected) return "VPN: Connected (Right click to disconnect)";
        if (networkIcon.ethernetConnected) return "Ethernet: Connected (Right click to connect VPN)";
        if (networkIcon.wifiConnected) return "WiFi: " + networkIcon.wifiSignal + "% (Right click to connect VPN)";
        return "Disconnected (Right click to connect VPN)";
    }

    signal clicked(var mouse)

    property bool ethernetConnected: false
    property bool wifiConnected: false
    property bool vpnConnected: false
    property bool piaRunning: false
    property int wifiSignal: 0

    readonly property string iconEthernet: "󰈀"
    readonly property string iconWifiFull: "󰤨"
    readonly property string iconWifiHigh: "󰤥"
    readonly property string iconWifiMed: "󰤢"
    readonly property string iconWifiLow: "󰤟"
    readonly property string iconWifiNone: "󰤯"
    readonly property string iconDisconnected: "󰤮"
    readonly property string iconVpn: "󰌾"

    Process {
        id: ethCheck
        command: ["sh", "-c", "grep -q up /sys/class/net/enp*/operstate 2>/dev/null && echo up || echo down"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (networkIcon.ethernetConnected !== connected) networkIcon.ethernetConnected = connected;
            }
        }
    }

    Process {
        id: wifiCheck
        command: ["sh", "-c", "cat /sys/class/net/wlan0/operstate 2>/dev/null || echo down"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (networkIcon.wifiConnected !== connected) networkIcon.wifiConnected = connected;
                if (connected) wifiSignalCheck.running = true;
                else networkIcon.wifiSignal = 0;
            }
        }
    }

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
                                networkIcon.wifiSignal = percent;
                            }
                        }
                    }
                }
            }
        }
    }

    Process {
        id: vpnCheck
        command: ["sh", "-c", "grep -q 'tun\\|wg\\|pia' /proc/net/dev && echo up || echo down"]
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (networkIcon.vpnConnected !== connected) networkIcon.vpnConnected = connected;
            }
        }
    }

    Process { id: vpnToggle }

    Process {
        id: piaCheck
        command: ["sh", "-c", "pgrep -x pia-client > /dev/null && echo running || echo stopped"]
        stdout: SplitParser {
            onRead: data => { networkIcon.piaRunning = data.trim() === 'running'; }
        }
    }

    function toggleVpn() {
        if (!networkIcon.piaRunning) {
            vpnToggle.command = ["sh", "-c", "nohup /opt/piavpn/bin/pia-client --quiet > /dev/null 2>&1 &"];
        } else {
            if (networkIcon.vpnConnected) {
                vpnToggle.command = ["piactl", "disconnect"];
            } else {
                vpnToggle.command = ["piactl", "connect"];
            }
        }
        vpnToggle.running = true;
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            ethCheck.running = true;
            wifiCheck.running = true;
            vpnCheck.running = true;
            piaCheck.running = true;
        }
    }

    Text {
        anchors.centerIn: parent
        text: {
            if (networkIcon.ethernetConnected) return networkIcon.iconEthernet;
            if (networkIcon.wifiConnected) {
                if (networkIcon.wifiSignal >= 80) return networkIcon.iconWifiFull;
                if (networkIcon.wifiSignal >= 60) return networkIcon.iconWifiHigh;
                if (networkIcon.wifiSignal >= 40) return networkIcon.iconWifiMed;
                if (networkIcon.wifiSignal >= 20) return networkIcon.iconWifiLow;
                return networkIcon.iconWifiNone;
            }
            return networkIcon.iconDisconnected;
        }
        color: {
            if (networkIcon.ethernetConnected || networkIcon.wifiConnected) return Theme.Theme.text;
            return Theme.Theme.textMuted;
        }
        font.pixelSize: Theme.Theme.fontSizeLarge
    }

    Text {
        visible: networkIcon.vpnConnected
        text: networkIcon.iconVpn
        color: Theme.Theme.text
        font.pixelSize: Theme.Theme.fontSizeSmall
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 2
        anchors.bottomMargin: 2
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                networkIcon.toggleVpn();
            } else {
                networkIcon.clicked(mouse);
            }
        }
    }
}
