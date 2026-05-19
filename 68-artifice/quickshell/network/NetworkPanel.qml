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
        }
    }
}
