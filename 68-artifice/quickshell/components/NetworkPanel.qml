import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: networkPanel
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-network-panel"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Close on click outside
    MouseArea {
        anchors.fill: parent
        onPressed: networkPanel.visible = false
        z: -1
    }

    property string ipInfo: "Loading..."
    property bool vpnConnected: false

    // Process to get IP info
    Process {
        id: ipCheck
        command: ["sh", "-c", "ip -brief -color=never a | grep -v 'lo' | awk '{print $1 \" \" $3}'"]
        stdout: SplitParser {
            onRead: data => {
                networkPanel.ipInfo = data.trim();
            }
        }
    }

    // Process to control VPN
    Process {
        id: vpnControl
    }
    
    function toggleVpn() {
        if (networkPanel.vpnConnected) {
            vpnControl.command = ["piactl", "disconnect"];
        } else {
            vpnControl.command = ["piactl", "connect"];
        }
        vpnControl.running = true;
    }

    function refresh() {
        ipCheck.running = true;
    }

    onVisibleChanged: {
        if (visible) refresh();
    }

    Rectangle {
        id: centerRect
        // Align near the network icon (right side)
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingSmall + 40 // Offset to not cover the bar completely if needed, or align with icon
        y: theme.spacingSmall 
        
        width: 300
        height: contentColumn.height + theme.spacingLarge * 2
        
        color: theme.surface
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        Column {
            id: contentColumn
            width: parent.width - theme.spacingLarge * 2
            x: theme.spacingLarge
            y: theme.spacingLarge
            spacing: theme.spacingMedium
            
            Text {
                text: "Network Interface"
                color: theme.text
                font.pixelSize: theme.fontSizeHeader
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            Rectangle {
                height: 1
                width: parent.width
                color: theme.border
            }
            
            // IP Info Display
            Text {
                text: networkPanel.ipInfo
                color: theme.text
                font.pixelSize: theme.fontSizeMedium
                wrapMode: Text.Wrap
                width: parent.width
            }

            Rectangle {
                height: 1
                width: parent.width
                color: theme.border
            }

            // VPN Toggle
            Row {
                width: parent.width
                height: 40
                spacing: theme.spacingMedium
                
                Text {
                    text: "VPN (PIA)"
                    color: theme.text
                    font.pixelSize: theme.fontSizeMedium
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Rectangle { 
                    // Spacer
                    width: parent.width - parent.children[0].width - parent.children[2].width - parent.spacing
                    height: 1
                    color: "transparent"
                }

                Rectangle {
                    width: 60
                    height: 30
                    radius: 15
                    color: networkPanel.vpnConnected ? theme.accent : theme.surfaceVariant
                    anchors.verticalCenter: parent.verticalCenter
                    
                    Text {
                        anchors.centerIn: parent
                        text: networkPanel.vpnConnected ? "ON" : "OFF"
                        color: networkPanel.vpnConnected ? theme.background : theme.text
                        font.bold: true
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: networkPanel.toggleVpn()
                    }
                }
            }
        }
    }
}
