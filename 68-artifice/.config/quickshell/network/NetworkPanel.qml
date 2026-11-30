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
    
    property var downloadHistory: Services.NetworkService.downloadHistory
    property var uploadHistory: Services.NetworkService.uploadHistory

    property int graphMode: 0 // 0: Combined, 1: Download, 2: Upload
    property string selectedSsid: ""
    onSelectedSsidChanged: Services.NetworkService.wifiConnectError = ""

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

            // Graph Toggles
            Row {
                width: parent.width
                spacing: Theme.Theme.spacingLarge
                
                Text { 
                    text: "Combined"
                    color: networkPanel.graphMode === 0 ? Theme.Theme.text : Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    font.bold: networkPanel.graphMode === 0
                    MouseArea { anchors.fill: parent; onClicked: networkPanel.graphMode = 0 }
                }
                Text { 
                    text: "Download"
                    color: networkPanel.graphMode === 1 ? Theme.Theme.accent : Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    font.bold: networkPanel.graphMode === 1
                    MouseArea { anchors.fill: parent; onClicked: networkPanel.graphMode = 1 }
                }
                Text { 
                    text: "Upload"
                    color: networkPanel.graphMode === 2 ? Theme.Theme.text : Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    font.bold: networkPanel.graphMode === 2
                    MouseArea { anchors.fill: parent; onClicked: networkPanel.graphMode = 2 }
                }
            }

            // History Graph
            Canvas {
                id: graphCanvas
                width: parent.width
                height: 80
                
                property var dlHistory: networkPanel.downloadHistory
                property var ulHistory: networkPanel.uploadHistory
                
                onDlHistoryChanged: requestPaint()
                onUlHistoryChanged: requestPaint()
                Connections {
                    target: networkPanel
                    function onGraphModeChanged() { graphCanvas.requestPaint(); }
                }
                
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    
                    if (!dlHistory || dlHistory.length === 0) return;
                    
                    var showDl = networkPanel.graphMode === 0 || networkPanel.graphMode === 1;
                    var showUl = networkPanel.graphMode === 0 || networkPanel.graphMode === 2;
                    
                    var dataMax = 100 * 1024; // At least 100 KB/s scale
                    for (var i = 0; i < dlHistory.length; i++) {
                        if (showDl && dlHistory[i] > dataMax) dataMax = dlHistory[i];
                        if (showUl && ulHistory && ulHistory[i] > dataMax) dataMax = ulHistory[i];
                    }
                    
                    function getNiceMax(maxVal) {
                        var unit = 1024;
                        if (maxVal > 1024 * 1024) unit = 1024 * 1024;
                        else if (maxVal > 1024) unit = 1024;
                        
                        var valInUnit = maxVal / unit;
                        var niceMaxs = [2, 4, 6, 8, 10, 20, 40, 60, 80, 100, 200, 400, 600, 800, 1000];
                        for (var j = 0; j < niceMaxs.length; j++) {
                            if (niceMaxs[j] >= valInUnit) return niceMaxs[j] * unit;
                        }
                        return Math.ceil(valInUnit / 2) * 2 * unit;
                    }
                    
                    var scaleMax = getNiceMax(dataMax);
                    
                    var pointWidth = width / 29; // 30 points = 29 segments
                    
                    function drawGraph(history, color, fillOpacity) {
                        if (!history || history.length === 0) return;
                        
                        ctx.beginPath();
                        var startOffset = 30 - history.length;
                        ctx.moveTo(startOffset * pointWidth, height);
                        
                        for (var i = 0; i < history.length; i++) {
                            var x = (i + startOffset) * pointWidth;
                            var y = height - (history[i] / scaleMax) * height;
                            ctx.lineTo(x, y);
                        }
                        
                        ctx.lineTo(width, height);
                        ctx.lineTo(width, height); // To bottom right
                        ctx.lineTo(startOffset * pointWidth, height); // Back to start bottom
                        ctx.closePath();
                        
                        ctx.fillStyle = color;
                        ctx.globalAlpha = fillOpacity;
                        ctx.fill();
                        
                        ctx.globalAlpha = 1.0;
                        ctx.strokeStyle = color;
                        ctx.lineWidth = 2;
                        
                        ctx.beginPath();
                        for (var j = 0; j < history.length; j++) {
                            var posX = (j + startOffset) * pointWidth;
                            var posY = height - (history[j] / scaleMax) * height;
                            if (j === 0) ctx.moveTo(posX, posY);
                            else ctx.lineTo(posX, posY);
                        }
                        ctx.stroke();
                    }
                    
                    // Upload (behind)
                    if (showUl) drawGraph(ulHistory, Theme.Theme.textMuted, 0.2);
                    // Download (front)
                    if (showDl) drawGraph(dlHistory, Theme.Theme.accent, 0.4);
                    
                    // Y-Axis and Grid
                    ctx.strokeStyle = Theme.Theme.border;
                    ctx.lineWidth = 1;
                    
                    var numSteps = 2; // 0, 50%, 100% to prevent overlap in 80px height
                    for (var k = 0; k <= numSteps; k++) {
                        var val = (scaleMax / numSteps) * k;
                        var lineY = height - (val / scaleMax) * height;
                        
                        ctx.globalAlpha = 0.4;
                        ctx.beginPath();
                        ctx.moveTo(0, lineY); ctx.lineTo(width, lineY);
                        ctx.stroke();
                        
                        ctx.fillStyle = Theme.Theme.text;
                        ctx.font = "10px sans-serif";
                        ctx.textAlign = "left";
                        ctx.globalAlpha = 0.9;
                        
                        if (k === numSteps) {
                            // Top most displaying the maximum scale value
                            ctx.fillText(networkPanel.formatSpeed(val), 2, lineY + 10);
                        } else if (k === 0) {
                            ctx.fillText("0 B/s", 2, height - 2);
                        } else {
                            ctx.fillText(networkPanel.formatSpeed(val), 2, lineY - 2);
                        }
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

            Rectangle { height: 1; width: parent.width; color: Theme.Theme.border; opacity: 0.3 }

            // WiFi Header
            RowLayout {
                width: parent.width
                spacing: Theme.Theme.spacingMedium

                Text {
                    text: "Wi-Fi Networks"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    font.bold: true
                    Layout.fillWidth: true
                }

                Text {
                    text: Services.NetworkService.wifiScanning ? "⏳ Scanning..." : "↻ Scan"
                    color: Theme.Theme.accent
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    font.bold: true
                    
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NetworkService.scanWifi()
                    }
                }
            }

            // WiFi List
            ListView {
                width: parent.width
                height: Math.min(count * 40 + (networkPanel.selectedSsid ? 40 : 0), 180)
                clip: true
                model: Services.NetworkService.wifiList
                delegate: wifiDelegate
                spacing: Theme.Theme.spacingTiny
                interactive: true
            }
        }
    }

    // WiFi Delegate Component
    Component {
        id: wifiDelegate
        Column {
            width: parent.width
            spacing: Theme.Theme.spacingTiny

            property bool isSelected: networkPanel.selectedSsid === modelData.ssid

            Rectangle {
                width: parent.width
                height: 36
                radius: Theme.Theme.radiusSmall
                color: modelData.connected ? Qt.rgba(Theme.Theme.accent.r, Theme.Theme.accent.g, Theme.Theme.accent.b, 0.15) : (mouseArea.containsMouse ? Theme.Theme.hover : "transparent")

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.Theme.spacingMedium
                    anchors.rightMargin: Theme.Theme.spacingMedium
                    spacing: Theme.Theme.spacingMedium

                    Text {
                        text: modelData.connected ? "●" : ""
                        color: Theme.Theme.accent
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        visible: modelData.connected
                    }

                    Text {
                        text: modelData.ssid
                        color: modelData.connected ? Theme.Theme.accent : Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        font.bold: modelData.connected
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }

                    Text {
                        text: modelData.security !== "open" ? "🔒" : ""
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeSmall
                    }

                    Text {
                        text: {
                            let sig = modelData.signal;
                            if (sig >= 4) return "󰤨";
                            if (sig == 3) return "󰤥";
                            if (sig == 2) return "󰤢";
                            if (sig == 1) return "󰤟";
                            return "󰤯";
                        }
                        color: modelData.connected ? Theme.Theme.accent : Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                    }
                }

                MouseArea {
                    id: mouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.connected) {
                            networkPanel.selectedSsid = networkPanel.selectedSsid === modelData.ssid ? "" : modelData.ssid;
                        } else if (modelData.security === "open") {
                            Services.NetworkService.connectWifi(modelData.ssid);
                        } else {
                            networkPanel.selectedSsid = networkPanel.selectedSsid === modelData.ssid ? "" : modelData.ssid;
                        }
                    }
                }
            }

            Loader {
                id: wifiDetailsLoader
                width: parent.width
                height: active ? (modelData.connected ? 36 : item ? item.implicitHeight : 40) : 0
                active: isSelected
                visible: active
                sourceComponent: modelData.connected ? disconnectButtonComponent : connectFormComponent
                property string networkSsid: modelData.ssid
                property bool networkConnected: modelData.connected
            }
        }
    }

    Component {
        id: disconnectButtonComponent
        Rectangle {
            width: parent.width
            height: 36
            color: "transparent"

            readonly property string ssid: parent.networkSsid

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.Theme.spacingMedium
                anchors.rightMargin: Theme.Theme.spacingMedium
                spacing: Theme.Theme.spacingSmall

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 90
                    height: 28
                    radius: Theme.Theme.radiusSmall
                    color: Theme.Theme.surfaceVariant

                    Text {
                        anchors.centerIn: parent
                        text: "Forget"
                        color: Theme.Theme.textMuted
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeSmall
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Services.NetworkService.disconnectWifi();
                            Services.NetworkService.forgetWifi(ssid);
                            networkPanel.selectedSsid = "";
                        }
                    }
                }

                Rectangle {
                    width: 100
                    height: 28
                    radius: Theme.Theme.radiusSmall
                    color: Theme.Theme.error

                    Text {
                        anchors.centerIn: parent
                        text: "Disconnect"
                        color: Theme.Theme.background
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeSmall
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Services.NetworkService.disconnectWifi();
                            networkPanel.selectedSsid = "";
                        }
                    }
                }
            }
        }
    }

    Component {
        id: connectFormComponent
        Column {
            width: parent.width
            spacing: Theme.Theme.spacingTiny

            readonly property string ssid: parent.networkSsid

            Text {
                width: parent.width
                text: Services.NetworkService.wifiConnectError
                color: Theme.Theme.error
                font.pixelSize: Theme.Theme.fontSizeSmall
                wrapMode: Text.WordWrap
                visible: Services.NetworkService.wifiConnectError !== ""
            }

            RowLayout {
                width: parent.width
                spacing: Theme.Theme.spacingMedium

                Rectangle {
                    Layout.fillWidth: true
                    height: 30
                    color: Theme.Theme.surfaceVariant
                    radius: Theme.Theme.radiusSmall
                    border.color: Theme.Theme.border
                    border.width: 1

                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.Theme.text
                        echoMode: TextInput.Password
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        focus: true
                        enabled: !Services.NetworkService.wifiConnecting
                        Keys.onReturnPressed: {
                            Services.NetworkService.connectWifi(ssid, passwordInput.text);
                        }

                        Text {
                            text: "Enter password..."
                            color: Theme.Theme.textMuted
                            visible: !parent.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Rectangle {
                    width: 90
                    height: 30
                    radius: Theme.Theme.radiusSmall
                    color: Services.NetworkService.wifiConnecting ? Theme.Theme.surfaceVariant : Theme.Theme.accent
                    opacity: Services.NetworkService.wifiConnecting ? 0.6 : 1.0

                    Text {
                        anchors.centerIn: parent
                        text: Services.NetworkService.wifiConnecting ? "..." : "Connect"
                        color: Services.NetworkService.wifiConnecting ? Theme.Theme.textMuted : Theme.Theme.primaryText
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeSmall
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Services.NetworkService.wifiConnecting ? Qt.ArrowCursor : Qt.PointingHandCursor
                        enabled: !Services.NetworkService.wifiConnecting
                        onClicked: {
                            Services.NetworkService.connectWifi(ssid, passwordInput.text);
                        }
                    }
                }
            }
        }
    }
}
