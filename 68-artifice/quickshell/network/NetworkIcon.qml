import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: networkIcon

    width: Theme.Theme.barItemWidth
    height: Theme.Theme.barItemHeight
    color: mouseArea.containsMouse ? Theme.Theme.hover : "transparent"
    radius: Theme.Theme.radiusSmall

    ToolTip.visible: mouseArea.containsMouse
    ToolTip.delay: 500
    ToolTip.text: {
        if (!Services.NetworkService.piaRunning) return "Private Internet Access (Right click to open)";
        if (Services.NetworkService.vpnConnected) return "VPN: Connected (Right click to disconnect)";
        if (Services.NetworkService.ethernetConnected) return "Ethernet: Connected (Right click to connect VPN)";
        if (Services.NetworkService.wifiConnected) return "WiFi: " + Services.NetworkService.wifiSignal + "% (Right click to connect VPN)";
        return "Disconnected (Right click to connect VPN)";
    }

    signal clicked(var mouse)

    property bool vpnConnected: Services.NetworkService.vpnConnected

    readonly property string iconEthernet: "󰈀"
    readonly property string iconWifiFull: "󰤨"
    readonly property string iconWifiHigh: "󰤥"
    readonly property string iconWifiMed: "󰤢"
    readonly property string iconWifiLow: "󰤟"
    readonly property string iconWifiNone: "󰤯"
    readonly property string iconDisconnected: "󰤮"
    readonly property string iconVpn: "󰌾"

    function toggleVpn() {
        Services.NetworkService.toggleVpn();
    }

    Text {
        anchors.centerIn: parent
        text: {
            if (Services.NetworkService.ethernetConnected) return networkIcon.iconEthernet;
            if (Services.NetworkService.wifiConnected) {
                if (Services.NetworkService.wifiSignal >= 80) return networkIcon.iconWifiFull;
                if (Services.NetworkService.wifiSignal >= 60) return networkIcon.iconWifiHigh;
                if (Services.NetworkService.wifiSignal >= 40) return networkIcon.iconWifiMed;
                if (Services.NetworkService.wifiSignal >= 20) return networkIcon.iconWifiLow;
                return networkIcon.iconWifiNone;
            }
            return networkIcon.iconDisconnected;
        }
        color: {
            if (Services.NetworkService.ethernetConnected || Services.NetworkService.wifiConnected) return Theme.Theme.text;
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
