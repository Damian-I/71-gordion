import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../../" as Root

Rectangle {
    id: networkIcon
    Root.Theme { id: theme }
    
    width: theme.barItemWidth
    height: theme.barItemHeight
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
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
    
    
    
    // State properties
    property bool ethernetConnected: false
    property bool wifiConnected: false
    property bool vpnConnected: false
    property bool piaRunning: false
    property int wifiSignal: 0 // 0-100
    
    // Constants for icons
    readonly property string iconEthernet: "󰈀"
    readonly property string iconWifiFull: "󰤨"
    readonly property string iconWifiHigh: "󰤥"
    readonly property string iconWifiMed: "󰤢"
    readonly property string iconWifiLow: "󰤟"
    readonly property string iconWifiNone: "󰤯"
    readonly property string iconDisconnected: "󰤮"
    readonly property string iconVpn: "󰌾"
    
    // Check Ethernet Status
    Process {
        id: ethCheck
        // Check if any enp* interface is up using grep
        command: ["sh", "-c", "grep -q up /sys/class/net/enp*/operstate 2>/dev/null && echo up || echo down"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (networkIcon.ethernetConnected !== connected) {
                    networkIcon.ethernetConnected = connected;
                }
            }
        }
    }

    // Check WiFi Status
    Process {
        id: wifiCheck
        command: ["sh", "-c", "cat /sys/class/net/wlan0/operstate 2>/dev/null || echo down"]
        running: true
        stdout: SplitParser {
             onRead: data => {
                const connected = data.trim() === 'up';
                 if (networkIcon.wifiConnected !== connected) {
                    networkIcon.wifiConnected = connected;
                }
                
                // If wifi is up, check signal strength
                if (connected) {
                    wifiSignalCheck.running = true;
                } else {
                    networkIcon.wifiSignal = 0;
                }
            }
        }
    }
    
    // Check WiFi Signal Strength
    Process {
        id: wifiSignalCheck
        command: ["cat", "/proc/net/wireless"]
        stdout: SplitParser {
            onRead: data => {
                // Parse /proc/net/wireless
                // Example line:  wlan0: 0000   50.  -60.  -256        0      0      0      0      0        0
                // The link quality is usually the 3rd field (index 2 after split) or parsed by finding the colon
                
                const lines = data.trim().split('\n');
                for (let line of lines) {
                    if (line.includes("wlan0:")) {
                        // primitive parsing
                        // remove reliable-but-messy whitespace
                        const parts = line.trim().split(/\s+/);
                         // parts[0] is "wlan0:"
                         // parts[1] is status
                         // parts[2] is link quality (often formatted like "50.")
                         
                         let qualityStr = parts[2];
                         if (qualityStr) {
                             // Remove trailing dot if present
                             qualityStr = qualityStr.replace('.', '');
                             let quality = parseInt(qualityStr);
                             if (!isNaN(quality)) {
                                 // Usually out of 70 or 100, but let's assume raw value for now or map it
                                 // If it's link quality (0-70), map to %
                                 // Let's assume it's roughly 0-70 based on common drivers
                                 let percent = Math.min(100, Math.round((quality / 70.0) * 100));
                                 networkIcon.wifiSignal = percent;
                             }
                         }
                    }
                }
            }
        }
    }

    // Check VPN Status
    Process {
        id: vpnCheck
        command: ["sh", "-c", "grep -q 'tun\\|wg\\|pia' /proc/net/dev && echo up || echo down"]
        stdout: SplitParser {
            onRead: data => {
                const connected = data.trim() === 'up';
                if (networkIcon.vpnConnected !== connected) {
                    networkIcon.vpnConnected = connected;
                }
            }
        }
    }

    // VPN Toggle Process
    Process {
        id: vpnToggle
    }
    
    // PIA Check Process
    Process {
        id: piaCheck
        command: ["sh", "-c", "pgrep -x pia-client > /dev/null && echo running || echo stopped"]
        stdout: SplitParser {
            onRead: data => {
                networkIcon.piaRunning = data.trim() === 'running';
            }
        }
    }
    
    function toggleVpn() {
        if (!networkIcon.piaRunning) {
             vpnToggle.command = ["/opt/piavpn/bin/pia-client"]; // Try standard path
             // Or just "pia-client" if in path, but usually it's in /opt/piavpn/bin/
             // Let's try running it as a detached process or via sh to avoid blocking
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

    // Checking Timer
    Timer {
        interval: 3000 // Check every 3 seconds
        running: true
        repeat: true
        onTriggered: {
            ethCheck.running = true;
            wifiCheck.running = true;
            vpnCheck.running = true;
            piaCheck.running = true;
            // wifiSignalCheck is triggered by wifiCheck if connected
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
            if (networkIcon.ethernetConnected || networkIcon.wifiConnected) return theme.text;
            return theme.textMuted; 
        }
        font.pixelSize: theme.fontSizeLarge
    }

    Text {
        visible: networkIcon.vpnConnected
        text: networkIcon.iconVpn
        color: theme.text
        font.pixelSize: 10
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
