import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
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

    MouseArea {
        anchors.fill: parent
        onPressed: networkPanel.visible = false
        z: -1
    }

    property string activeInterface: Services.NetworkService.activeInterface
    property string ipv4: Services.NetworkService.ipv4
    property bool vpnConnected: Services.NetworkService.vpnConnected
    
    property double downloadSpeed: Services.NetworkService.downloadSpeed
    property double uploadSpeed: Services.NetworkService.uploadSpeed

    function formatSpeed(bytes) {
        if (bytes < 1024) return bytes.toFixed(0) + " B/s";
        if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KB/s";
        return (bytes / (1024 * 1024)).toFixed(1) + " MB/s";
    }

    function toggleVpn() {
        Services.NetworkService.toggleVpn();
    }

    function refresh() { Services.NetworkService.refresh(); }

    onVisibleChanged: {
        Services.NetworkService.activeTracking = visible;
        if (visible) refresh();
    }

    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.networkWidth
        height: contentColumn.height + Theme.Theme.spacingLarge * 2

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        Column {
            id: contentColumn
            width: parent.width - Theme.Theme.spacingLarge * 2
            x: Theme.Theme.spacingLarge
            y: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingLarge

            // Header
            Text {
                text: "Network Status"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeLarge
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignLeft
            }

            // Connection Info Card
            Rectangle {
                width: parent.width
                height: infoCol.height + Theme.Theme.spacingMedium * 2
                color: Theme.Theme.primary
                radius: Theme.Theme.radiusMedium
                
                Column {
                    id: infoCol
                    width: parent.width - Theme.Theme.spacingMedium * 2
                    anchors.centerIn: parent
                    spacing: Theme.Theme.spacingSmall

                    Row {
                        width: parent.width
                        Text { text: "Interface"; color: Theme.Theme.primaryText; opacity: 0.8; font.pixelSize: Theme.Theme.fontSizeSmall; width: 80 }
                        Text { text: networkPanel.activeInterface; color: Theme.Theme.primaryText; font.pixelSize: Theme.Theme.fontSizeNormal; font.bold: true }
                    }

                    Row {
                        width: parent.width
                        Text { text: "IPv4"; color: Theme.Theme.primaryText; opacity: 0.8; font.pixelSize: Theme.Theme.fontSizeSmall; width: 80 }
                        Text { text: networkPanel.ipv4; color: Theme.Theme.primaryText; font.pixelSize: Theme.Theme.fontSizeNormal; font.bold: true }
                    }
                }
            }

            // Speeds
            Row {
                width: parent.width
                spacing: Theme.Theme.spacingLarge

                // Download
                Column {
                    width: (parent.width - parent.spacing) / 2
                    spacing: Theme.Theme.spacingTiny
                    Text { text: "Download"; color: Theme.Theme.textMuted; font.pixelSize: Theme.Theme.fontSizeSmall }
                    Text { 
                        text: formatSpeed(networkPanel.downloadSpeed)
                        color: Theme.Theme.accent
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        font.bold: true
                    }
                }

                // Upload
                Column {
                    width: (parent.width - parent.spacing) / 2
                    spacing: Theme.Theme.spacingTiny
                    Text { text: "Upload"; color: Theme.Theme.textMuted; font.pixelSize: Theme.Theme.fontSizeSmall }
                    Text { 
                        text: formatSpeed(networkPanel.uploadSpeed)
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        font.bold: true
                    }
                }
            }

            Rectangle { height: 1; width: parent.width; color: Theme.Theme.border; opacity: 0.3 }

            // VPN Toggle
            RowLayout {
                width: parent.width
                height: 40
                spacing: Theme.Theme.spacingMedium

                Text {
                    text: "Toggle VPN (PIA)"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeNormal
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 50
                    height: 24
                    radius: Theme.Theme.radiusPill
                    color: networkPanel.vpnConnected ? Theme.Theme.accent : Theme.Theme.surfaceVariant
                    Layout.alignment: Qt.AlignVCenter
                    
                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: networkPanel.vpnConnected ? Theme.Theme.background : Theme.Theme.textMuted
                        anchors.verticalCenter: parent.verticalCenter
                        x: networkPanel.vpnConnected ? parent.width - width - 3 : 3
                        
                        Behavior on x { NumberAnimation { duration: 150 } }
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
