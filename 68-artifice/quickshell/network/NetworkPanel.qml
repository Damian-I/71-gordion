import QtQuick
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

    property string ipInfo: Services.NetworkService.ipInfo
    property string ipv4: Services.NetworkService.ipv4
    property bool vpnConnected: Services.NetworkService.vpnConnected

    function toggleVpn() {
        Services.NetworkService.toggleVpn();
    }

    function refresh() { Services.NetworkService.refresh(); }

    onVisibleChanged: {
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
            spacing: Theme.Theme.spacingMedium

            Text {
                text: "Network Interface"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeHeader
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle { height: 1; width: parent.width; color: Theme.Theme.border }

            Text {
                text: "Interface: " + networkPanel.ipInfo
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeSmall
                wrapMode: Text.Wrap
                width: parent.width
            }

            Text {
                text: "IPv4: " + networkPanel.ipv4
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                font.bold: true
                width: parent.width
            }

            Rectangle { height: 1; width: parent.width; color: Theme.Theme.border }

            Row {
                width: parent.width
                height: 40
                spacing: Theme.Theme.spacingMedium

                Text {
                    text: "VPN (PIA)"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    width: parent.width - parent.children[0].width - parent.children[2].width - parent.spacing
                    height: 1
                    color: "transparent"
                }

                Rectangle {
                    width: 60
                    height: 30
                    radius: Theme.Theme.radiusPill
                    color: networkPanel.vpnConnected ? Theme.Theme.accent : Theme.Theme.surfaceVariant
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: networkPanel.vpnConnected ? "ON" : "OFF"
                        color: networkPanel.vpnConnected ? Theme.Theme.background : Theme.Theme.text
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
