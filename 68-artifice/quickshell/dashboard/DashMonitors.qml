import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.theme as Theme
import qs.services as Services

Item {
    id: monitorsTab
    implicitHeight: 620
    implicitWidth: parent ? parent.width : Theme.Theme.dashboardWidth

    property var selectedMonitor: null

    function getMonitorX(monitor) {
        if (!monitor || !monitor.position) return 0;
        var parts = monitor.position.split('x');
        return parseInt(parts[0]) || 0;
    }

    function getMonitorY(monitor) {
        if (!monitor || !monitor.position) return 0;
        var parts = monitor.position.split('x');
        return parseInt(parts[1]) || 0;
    }

    // Refresh selected monitor details when monitorList updates
    onSelectedMonitorChanged: {
        if (selectedMonitor) {
            // Find updated monitor in list
            for (var i = 0; i < Services.MonitorService.monitorList.length; i++) {
                if (Services.MonitorService.monitorList[i].output === selectedMonitor.output) {
                    selectedMonitor = Services.MonitorService.monitorList[i];
                    break;
                }
            }
        }
    }

    Connections {
        target: Services.MonitorService
        function onMonitorListChanged() {
            if (Services.MonitorService.monitorList.length > 0) {
                if (!selectedMonitor) {
                    selectedMonitor = Services.MonitorService.monitorList[0];
                } else {
                    // Update reference to updated object
                    for (var i = 0; i < Services.MonitorService.monitorList.length; i++) {
                        if (Services.MonitorService.monitorList[i].output === selectedMonitor.output) {
                            selectedMonitor = Services.MonitorService.monitorList[i];
                            break;
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.Theme.spacingMedium

        Text {
            text: "Display Settings"
            font.pixelSize: Theme.Theme.fontSizeLarge
            font.bold: true
            color: Theme.Theme.text
            Layout.alignment: Qt.AlignHCenter
        }

        Text {
            text: "Drag monitors to rearrange. Changes apply instantly."
            font.pixelSize: Theme.Theme.fontSizeCaption
            color: Theme.Theme.textMuted
            Layout.alignment: Qt.AlignHCenter
        }

        // Visual Layout Canvas
        Rectangle {
            id: layoutCanvas
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            color: Theme.Theme.surface
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            radius: Theme.Theme.radiusLarge
            clip: true

            // Grid Background
            ShaderEffect {
                anchors.fill: parent
                opacity: 0.05
            }

            // Bounds calculations for visualizer scaling
            property real minX: 0
            property real maxX: 0
            property real minY: 0
            property real maxY: 0
            property real virtualWidth: 100
            property real virtualHeight: 100
            property real visualScale: 1.0

            function updateScale() {
                var list = Services.MonitorService.monitorList;
                if (list.length === 0) return;

                var first = list[0];
                var fx = getMonitorX(first);
                var fy = getMonitorY(first);
                
                var l_minX = fx;
                var l_maxX = fx + first.width;
                var l_minY = fy;
                var l_maxY = fy + first.height;

                for (var i = 1; i < list.length; i++) {
                    var m = list[i];
                    var mx = getMonitorX(m);
                    var my = getMonitorY(m);
                    
                    if (mx < l_minX) l_minX = mx;
                    if (mx + m.width > l_maxX) l_maxX = mx + m.width;
                    if (my < l_minY) l_minY = my;
                    if (my + m.height > l_maxY) l_maxY = my + m.height;
                }

                minX = l_minX;
                maxX = l_maxX;
                minY = l_minY;
                maxY = l_maxY;

                virtualWidth = maxX - minX;
                virtualHeight = maxY - minY;

                if (virtualWidth <= 0) virtualWidth = 100;
                if (virtualHeight <= 0) virtualHeight = 100;

                var padding = 40;
                var scaleX = (layoutCanvas.width - padding * 2) / virtualWidth;
                var scaleY = (layoutCanvas.height - padding * 2) / virtualHeight;
                visualScale = Math.min(scaleX, scaleY);
                if (visualScale > 0.1) visualScale = Math.min(visualScale, 0.08); // cap max scale to avoid huge boxes
            }

            onWidthChanged: updateScale()
            onHeightChanged: updateScale()
            
            Connections {
                target: Services.MonitorService
                function onMonitorListChanged() { layoutCanvas.updateScale(); }
            }

            Component.onCompleted: updateScale()

            // Visual Monitors Container
            Item {
                anchors.centerIn: parent
                width: layoutCanvas.virtualWidth * layoutCanvas.visualScale
                height: layoutCanvas.virtualHeight * layoutCanvas.visualScale

                Repeater {
                    model: Services.MonitorService.monitorList

                    Rectangle {
                        id: monitorRect
                        
                        // Local positions
                        property real actualX: getMonitorX(modelData)
                        property real actualY: getMonitorY(modelData)
                        
                        x: (actualX - layoutCanvas.minX) * layoutCanvas.visualScale
                        y: (actualY - layoutCanvas.minY) * layoutCanvas.visualScale
                        width: modelData.width * layoutCanvas.visualScale
                        height: modelData.height * layoutCanvas.visualScale

                        color: selectedMonitor && selectedMonitor.output === modelData.output
                               ? Theme.Theme.surfaceVariant
                               : Theme.Theme.surface
                               
                        border.color: selectedMonitor && selectedMonitor.output === modelData.output
                                      ? Theme.Theme.primary
                                      : Theme.Theme.border
                                      
                        border.width: selectedMonitor && selectedMonitor.output === modelData.output ? 2 : 1
                        radius: Theme.Theme.radiusMedium

                        // Selection/Drag Indicator Glow
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -2
                            color: "transparent"
                            border.color: Theme.Theme.primary
                            border.width: 1
                            radius: Theme.Theme.radiusMedium + 2
                            visible: selectedMonitor && selectedMonitor.output === modelData.output
                            opacity: 0.5
                        }

                        // Monitor Label / Details
                        Column {
                            anchors.centerIn: parent
                            spacing: 2
                            
                            Text {
                                text: modelData.output
                                color: Theme.Theme.text
                                font.bold: true
                                font.pixelSize: Theme.Theme.fontSizeMedium
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                            
                            Text {
                                text: modelData.width + "x" + modelData.height + " @ " + Math.round(modelData.refresh_rate) + "Hz"
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            
                            property int dragStartX: 0
                            property int dragStartY: 0
                            property int monitorStartX: 0
                            property int monitorStartY: 0
                            property bool dragging: false

                            onPressed: (mouse) => {
                                dragStartX = mouse.x;
                                dragStartY = mouse.y;
                                monitorStartX = getMonitorX(modelData);
                                monitorStartY = getMonitorY(modelData);
                                selectedMonitor = modelData;
                                dragging = true;
                            }

                            onPositionChanged: (mouse) => {
                                if (!dragging) return;
                                var dx = mouse.x - dragStartX;
                                var dy = mouse.y - dragStartY;
                                
                                // Scaled actual coordinate offsets
                                var actualDx = Math.round(dx / layoutCanvas.visualScale);
                                var actualDy = Math.round(dy / layoutCanvas.visualScale);
                                
                                // Drag visual position immediately for smooth feedback
                                monitorRect.x = Math.max(0, Math.min(layoutCanvas.virtualWidth * layoutCanvas.visualScale - monitorRect.width, 
                                                (monitorStartX + actualDx - layoutCanvas.minX) * layoutCanvas.visualScale));
                                monitorRect.y = Math.max(0, Math.min(layoutCanvas.virtualHeight * layoutCanvas.visualScale - monitorRect.height, 
                                                (monitorStartY + actualDy - layoutCanvas.minY) * layoutCanvas.visualScale));
                            }

                            onReleased: {
                                if (!dragging) return;
                                dragging = false;
                                
                                // Calculate actual target coordinates
                                var targetX = layoutCanvas.minX + Math.round(monitorRect.x / layoutCanvas.visualScale);
                                var targetY = layoutCanvas.minY + Math.round(monitorRect.y / layoutCanvas.visualScale);

                                // Alignment / Edge Snapping (Threshold: 60 actual pixels)
                                var snapThreshold = 80;
                                var list = Services.MonitorService.monitorList;
                                var w = modelData.width;
                                var h = modelData.height;
                                
                                for (var i = 0; i < list.length; i++) {
                                    var other = list[i];
                                    if (other.output === modelData.output) continue;
                                    
                                    var otherX = getMonitorX(other);
                                    var otherY = getMonitorY(other);

                                    // Snap Left-Right Alignments
                                    if (Math.abs(targetX - (otherX + other.width)) < snapThreshold) {
                                        targetX = otherX + other.width;
                                    }
                                    if (Math.abs((targetX + modelData.width) - otherX) < snapThreshold) {
                                        targetX = otherX - modelData.width;
                                    }

                                    // Snap Top-Bottom Alignments
                                    if (Math.abs(targetY - (otherY + other.height)) < snapThreshold) {
                                        targetY = otherY + other.height;
                                    }
                                    if (Math.abs((targetY + modelData.height) - otherY) < snapThreshold) {
                                        targetY = otherY - modelData.height;
                                    }

                                    // Edge alignments
                                    if (Math.abs(targetY - otherY) < snapThreshold) {
                                        targetY = otherY;
                                    }
                                    if (Math.abs((targetY + modelData.height) - (otherY + other.height)) < snapThreshold) {
                                        targetY = otherY + other.height - modelData.height;
                                    }
                                    if (Math.abs(targetX - otherX) < snapThreshold) {
                                        targetX = otherX;
                                    }
                                    if (Math.abs((targetX + modelData.width) - (otherX + other.width)) < snapThreshold) {
                                        targetX = otherX + other.width - modelData.width;
                                    }
                                }

                                // Overlap Resolution: Check if target position overlaps with any other monitor
                                for (var i = 0; i < list.length; i++) {
                                    var other = list[i];
                                    if (other.output === modelData.output) continue;

                                    var ox = getMonitorX(other);
                                    var oy = getMonitorY(other);
                                    var ow = other.width;
                                    var oh = other.height;

                                    // Check intersection
                                    if (targetX < ox + ow && targetX + w > ox && targetY < oy + oh && targetY + h > oy) {
                                        // Intersecting! Resolve overlap by pushing to the closest non-overlapping edge
                                        var shiftLeft = (targetX + w) - ox;
                                        var shiftRight = (ox + ow) - targetX;
                                        var shiftUp = (targetY + h) - oy;
                                        var shiftDown = (oy + oh) - targetY;

                                        var minShift = Math.min(shiftLeft, shiftRight, shiftUp, shiftDown);

                                        if (minShift === shiftLeft) {
                                            targetX = ox - w;
                                        } else if (minShift === shiftRight) {
                                            targetX = ox + ow;
                                        } else if (minShift === shiftUp) {
                                            targetY = oy - h;
                                        } else {
                                            targetY = oy + oh;
                                        }
                                    }
                                }

                                var posStr = targetX + "x" + targetY;
                                console.log("[DashMonitors] Position set (overlap resolved):", modelData.output, posStr);
                                Services.MonitorService.setMonitor(modelData.output, modelData.mode, posStr, modelData.scale);
                            }
                        }
                    }
                }
            }
        }

        // Settings / Config Panel
        Rectangle {
            id: detailsCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.Theme.surface
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            radius: Theme.Theme.radiusLarge
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.Theme.spacingLarge
                spacing: Theme.Theme.spacingMedium
                visible: selectedMonitor !== null

                // Monitor Title
                RowLayout {
                    Layout.fillWidth: true
                    
                    ColumnLayout {
                        Text {
                            text: selectedMonitor ? selectedMonitor.output : ""
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeLarge
                            font.bold: true
                        }
                        Text {
                            text: selectedMonitor ? selectedMonitor.description : ""
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeCaption
                        }
                    }
                    
                    Item { Layout.fillWidth: true }
                    
                    Rectangle {
                        width: 70
                        height: 24
                        color: selectedMonitor && selectedMonitor.active ? Theme.Theme.primary : "transparent"
                        radius: Theme.Theme.radiusSmall
                        border.color: selectedMonitor && selectedMonitor.active ? "transparent" : Theme.Theme.border
                        border.width: 1
                        
                        Text {
                            anchors.centerIn: parent
                            text: selectedMonitor && selectedMonitor.active ? "Active" : "Inactive"
                            color: selectedMonitor && selectedMonitor.active ? Theme.Theme.primaryText : Theme.Theme.textMuted
                            font.bold: true
                            font.pixelSize: Theme.Theme.fontSizeSmall
                        }
                    }
                }

                // Split Options Grid
                GridLayout {
                    columns: 2
                    rowSpacing: Theme.Theme.spacingMedium
                    columnSpacing: Theme.Theme.spacingLarge
                    Layout.fillWidth: true

                    // 1. Resolution / Refresh Rate Dropdown Selection
                    Text {
                        text: "Resolution & Rate:"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                    }

                    ComboBox {
                        id: modeComboBox
                        Layout.fillWidth: true
                        model: selectedMonitor ? selectedMonitor.available_modes : []
                        
                        currentIndex: {
                            if (!selectedMonitor) return -1;
                            // Clean current mode string for matching: e.g. "1920x1080@60"
                            var cleanMode = selectedMonitor.mode;
                            if (cleanMode.indexOf("preferred") !== -1) return 0;
                            
                            for (var i = 0; i < model.length; i++) {
                                if (model[i] === cleanMode) return i;
                            }
                            return 0;
                        }

                        onActivated: (index) => {
                            if (!selectedMonitor) return;
                            var newMode = model[index];
                            console.log("[DashMonitors] Mode activated:", newMode);
                            Services.MonitorService.setMonitor(
                                selectedMonitor.output, 
                                newMode, 
                                selectedMonitor.position, 
                                selectedMonitor.scale
                            );
                        }

                        delegate: ItemDelegate {
                            width: modeComboBox.width
                            contentItem: Text {
                                text: modelData
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeMedium
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: highlighted ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                            }
                        }

                        indicator: Canvas {
                            x: modeComboBox.width - width - Theme.Theme.spacingMedium
                            y: (modeComboBox.height - height) / 2
                            width: 10
                            height: 6
                            contextType: "2d"

                            onPaint: {
                                context.reset();
                                context.moveTo(0, 0);
                                context.lineTo(width, 0);
                                context.lineTo(width / 2, height);
                                context.closePath();
                                context.fillStyle = Theme.Theme.text;
                                context.fill();
                            }
                        }

                        contentItem: Text {
                            leftPadding: Theme.Theme.spacingMedium
                            rightPadding: modeComboBox.indicator.width + modeComboBox.spacing
                            text: modeComboBox.displayText
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            color: Theme.Theme.text
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }

                        background: Rectangle {
                            implicitWidth: 200
                            implicitHeight: 30
                            color: Theme.Theme.surface
                            border.color: Theme.Theme.border
                            border.width: 1
                            radius: Theme.Theme.radiusSmall
                        }

                        popup: Popup {
                            y: modeComboBox.height
                            width: modeComboBox.width
                            implicitHeight: Math.min(200, contentItem.implicitHeight)
                            padding: 1

                            contentItem: ListView {
                                clip: true
                                implicitHeight: contentHeight
                                model: modeComboBox.popup.visible ? modeComboBox.delegateModel : null
                                currentIndex: modeComboBox.highlightedIndex

                                ScrollIndicator.vertical: ScrollIndicator { }
                            }

                            background: Rectangle {
                                border.color: Theme.Theme.border
                                border.width: 1
                                radius: Theme.Theme.radiusSmall
                                color: Theme.Theme.surface
                            }
                        }
                    }

                    // 2. Scale Configuration
                    Text {
                        text: "Scale:"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.Theme.spacingMedium

                        Slider {
                            id: scaleSlider
                            from: 1.0
                            to: 2.0
                            stepSize: 0.25
                            value: selectedMonitor ? selectedMonitor.scale : 1.0
                            Layout.fillWidth: true
                            
                            onMoved: {
                                if (selectedMonitor) {
                                    Services.MonitorService.setMonitor(
                                        selectedMonitor.output,
                                        selectedMonitor.mode,
                                        selectedMonitor.position,
                                        value
                                    );
                                }
                            }
                        }

                        Text {
                            text: (scaleSlider.value * 100).toFixed(0) + "%"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeMedium
                            font.bold: true
                            Layout.preferredWidth: 50
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }

            Text {
                text: "No monitor selected."
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeMedium
                anchors.centerIn: parent
                visible: selectedMonitor === null
            }
        }
    }
}
