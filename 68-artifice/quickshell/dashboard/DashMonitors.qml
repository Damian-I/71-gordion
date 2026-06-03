import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.theme as Theme
import qs.services as Services

Item {
    id: monitorsTab
    implicitHeight: mainColumn.implicitHeight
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

    function isMonitorPortrait(m) {
        return m && (m.transform === 1 || m.transform === 3 || m.transform === 5 || m.transform === 7);
    }

    function getMonitorWidth(m) {
        if (!m) return 0;
        return isMonitorPortrait(m) ? m.height : m.width;
    }

    function getMonitorHeight(m) {
        if (!m) return 0;
        return isMonitorPortrait(m) ? m.width : m.height;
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
        id: mainColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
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
                var l_maxX = fx + getMonitorWidth(first);
                var l_minY = fy;
                var l_maxY = fy + getMonitorHeight(first);

                for (var i = 1; i < list.length; i++) {
                    var m = list[i];
                    var mx = getMonitorX(m);
                    var my = getMonitorY(m);
                    var mw = getMonitorWidth(m);
                    var mh = getMonitorHeight(m);
                    
                    if (mx < l_minX) l_minX = mx;
                    if (mx + mw > l_maxX) l_maxX = mx + mw;
                    if (my < l_minY) l_minY = my;
                    if (my + mh > l_maxY) l_maxY = my + mh;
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
                        width: getMonitorWidth(modelData) * layoutCanvas.visualScale
                        height: getMonitorHeight(modelData) * layoutCanvas.visualScale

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
                            spacing: 4
                            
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

                            // Faint orientation arrow pointing to top of monitor
                            Text {
                                text: {
                                    var t = modelData.transform || 0;
                                    if (t === 0 || t === 4) return "↑";
                                    if (t === 1 || t === 5) return "→";
                                    if (t === 2 || t === 6) return "↓";
                                    if (t === 3 || t === 7) return "←";
                                    return "↑";
                                }
                                color: Theme.Theme.text
                                opacity: 0.15
                                font.pixelSize: 24
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Text {
                                text: isMonitorPortrait(modelData) ? "Vertical" : "Horizontal"
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeCaption
                                font.bold: true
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
                                
                                var actualDx = Math.round(dx / layoutCanvas.visualScale);
                                var actualDy = Math.round(dy / layoutCanvas.visualScale);
                                
                                monitorRect.x = (monitorStartX + actualDx - layoutCanvas.minX) * layoutCanvas.visualScale;
                                monitorRect.y = (monitorStartY + actualDy - layoutCanvas.minY) * layoutCanvas.visualScale;
                            }

                            onReleased: {
                                if (!dragging) return;
                                dragging = false;
                                
                                var targetX = layoutCanvas.minX + Math.round(monitorRect.x / layoutCanvas.visualScale);
                                var targetY = layoutCanvas.minY + Math.round(monitorRect.y / layoutCanvas.visualScale);

                                var snapThreshold = 80;
                                var list = Services.MonitorService.monitorList;
                                var w = getMonitorWidth(modelData);
                                var h = getMonitorHeight(modelData);
                                
                                for (var i = 0; i < list.length; i++) {
                                    var other = list[i];
                                    if (other.output === modelData.output) continue;
                                    
                                    var otherX = getMonitorX(other);
                                    var otherY = getMonitorY(other);
                                    var otherW = getMonitorWidth(other);
                                    var otherH = getMonitorHeight(other);

                                    if (Math.abs(targetX - (otherX + otherW)) < snapThreshold) {
                                        targetX = otherX + otherW;
                                    }
                                    if (Math.abs((targetX + w) - otherX) < snapThreshold) {
                                        targetX = otherX - w;
                                    }

                                    if (Math.abs(targetY - (otherY + otherH)) < snapThreshold) {
                                        targetY = otherY + otherH;
                                    }
                                    if (Math.abs((targetY + h) - otherY) < snapThreshold) {
                                        targetY = otherY - h;
                                    }

                                    if (Math.abs(targetY - otherY) < snapThreshold) {
                                        targetY = otherY;
                                    }
                                    if (Math.abs((targetY + h) - (otherY + otherH)) < snapThreshold) {
                                        targetY = otherY + otherH - h;
                                    }
                                    if (Math.abs(targetX - otherX) < snapThreshold) {
                                        targetX = otherX;
                                    }
                                    if (Math.abs((targetX + w) - (otherX + otherW)) < snapThreshold) {
                                        targetX = otherX + otherW - w;
                                    }
                                }

                                var hasOverlap = true;
                                var iterations = 0;
                                while (hasOverlap && iterations < 10) {
                                    hasOverlap = false;
                                    for (var i = 0; i < list.length; i++) {
                                        var other = list[i];
                                        if (other.output === modelData.output) continue;

                                        var ox = getMonitorX(other);
                                        var oy = getMonitorY(other);
                                        var ow = getMonitorWidth(other);
                                        var oh = getMonitorHeight(other);

                                        if (targetX < ox + ow && targetX + w > ox && targetY < oy + oh && targetY + h > oy) {
                                            hasOverlap = true;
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
                                            break;
                                        }
                                    }
                                    iterations++;
                                }

                                var posStr = targetX + "x" + targetY;
                                console.log("[DashMonitors] Position set (overlap resolved):", modelData.output, posStr);
                                Services.MonitorService.setMonitor(modelData.output, modelData.mode, posStr, modelData.scale, modelData.transform);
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
            Layout.preferredHeight: selectedMonitor !== null ? (detailsColumn.implicitHeight + Theme.Theme.spacingLarge * 2) : 60
            color: Theme.Theme.surface
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            radius: Theme.Theme.radiusLarge
            clip: true

            ColumnLayout {
                id: detailsColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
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
                                selectedMonitor.scale,
                                selectedMonitor.transform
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

                    // 2. Orientation Selection
                    Text {
                        text: "Orientation:"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                    }

                    ComboBox {
                        id: rotationComboBox
                        Layout.fillWidth: true
                        textRole: "text"
                        model: [
                            { text: "Horizontal", value: 0 },
                            { text: "Vertical", value: 1 },
                            { text: "Horizontal (Flipped)", value: 2 },
                            { text: "Vertical (Flipped)", value: 3 }
                        ]

                        currentIndex: {
                            if (!selectedMonitor) return -1;
                            var t = selectedMonitor.transform || 0;
                            for (var i = 0; i < model.length; i++) {
                                if (model[i].value === t) return i;
                            }
                            return 0;
                        }

                        onActivated: (index) => {
                            if (!selectedMonitor) return;
                            var newTransform = model[index].value;
                            Services.MonitorService.setMonitor(
                                selectedMonitor.output, 
                                selectedMonitor.mode, 
                                selectedMonitor.position, 
                                selectedMonitor.scale,
                                newTransform
                            );
                        }

                        delegate: ItemDelegate {
                            width: rotationComboBox.width
                            contentItem: Text {
                                text: modelData.text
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
                            x: rotationComboBox.width - width - Theme.Theme.spacingMedium
                            y: (rotationComboBox.height - height) / 2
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
                            rightPadding: rotationComboBox.indicator.width + rotationComboBox.spacing
                            text: rotationComboBox.displayText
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
                            y: rotationComboBox.height
                            width: rotationComboBox.width
                            implicitHeight: Math.min(200, contentItem.implicitHeight)
                            padding: 1

                            contentItem: ListView {
                                clip: true
                                implicitHeight: contentHeight
                                model: rotationComboBox.popup.visible ? rotationComboBox.delegateModel : null
                                currentIndex: rotationComboBox.highlightedIndex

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

                    // 3. Scale Configuration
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
                                        value,
                                        selectedMonitor.transform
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
            }

            Text {
                text: "No monitor selected."
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeMedium
                anchors.centerIn: parent
                visible: selectedMonitor === null
            }
        }

        Rectangle {
            id: colorCard
            Layout.fillWidth: true
            Layout.preferredHeight: colorColumn.implicitHeight + Theme.Theme.spacingLarge * 2
            color: Theme.Theme.surface
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            radius: Theme.Theme.radiusLarge
            clip: true

            Column {
                id: colorColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.Theme.spacingLarge
                spacing: Theme.Theme.spacingLarge

                RowLayout {
                    width: parent.width

                    Text {
                        text: "Night Light Controls"
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        font.bold: true
                        color: Theme.Theme.text
                        Layout.alignment: Qt.AlignVCenter
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: 44
                        height: 22
                        radius: 11
                        color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.surfaceVariant
                        Layout.alignment: Qt.AlignVCenter

                        Rectangle {
                            width: 18
                            height: 18
                            radius: 9
                            color: Services.NightlightService.active ? Theme.Theme.primaryText : Theme.Theme.textMuted
                            x: Services.NightlightService.active ? 24 : 2
                            anchors.verticalCenter: parent.verticalCenter

                            Behavior on x {
                                NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Services.NightlightService.toggle()
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.Theme.border
                    opacity: 0.3
                }

                Column {
                    width: parent.width
                    spacing: Theme.Theme.spacingSmall

                    Rectangle {
                        width: parent.width
                        height: 20
                        color: "transparent"

                        Text {
                            text: "Screen Temperature"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: Services.NightlightService.active ? Services.NightlightService.currentTemperature + "K" : "Disabled"
                            color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            font.bold: true
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item {
                        width: parent.width
                        height: 24

                        Rectangle {
                            id: dashSliderTrack
                            width: parent.width
                            height: 6
                            radius: 3
                            anchors.verticalCenter: parent.verticalCenter

                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: "#ff5e00" }
                                GradientStop { position: 0.5; color: "#ffb076" }
                                GradientStop { position: 1.0; color: "#a4c9fe" }
                            }
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            color: Theme.Theme.text
                            border.color: Theme.Theme.background
                            border.width: 2
                            anchors.verticalCenter: parent.verticalCenter

                            x: {
                                var min = 2000;
                                var max = 8000;
                                var t = Services.NightlightService.currentTemperature;
                                var clamped = Math.max(min, Math.min(max, t));
                                var percent = (clamped - min) / (max - min);
                                return percent * (parent.width - width);
                            }

                            Behavior on x {
                                enabled: !dashSliderMouse.dragActive
                                NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                            }
                        }

                        MouseArea {
                            id: dashSliderMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            property bool dragActive: false

                            onPressed: {
                                dragActive = true;
                                updateTemperature(mouse);
                            }
                            onPositionChanged: {
                                if (dragActive) updateTemperature(mouse);
                            }
                            onReleased: dragActive = false;
                            onCanceled: dragActive = false;

                            function updateTemperature(mouse) {
                                var min = 2000;
                                var max = 8000;
                                var percent = Math.max(0, Math.min(1, mouse.x / width));
                                var temp = Math.round(min + percent * (max - min));
                                temp = Math.round(temp / 100) * 100;
                                Services.NightlightService.setTemperature(temp);
                            }
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: Theme.Theme.spacingSmall

                    Rectangle {
                        width: parent.width
                        height: 20
                        color: "transparent"

                        Text {
                            text: "Screen Gamma"
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: Services.NightlightService.active ? Services.NightlightService.currentGamma + "%" : "Disabled"
                            color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            font.bold: true
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item {
                        width: parent.width
                        height: 24

                        Rectangle {
                            id: dashGammaSliderTrack
                            width: parent.width
                            height: 6
                            radius: 3
                            color: Theme.Theme.surfaceVariant
                            anchors.verticalCenter: parent.verticalCenter

                            Rectangle {
                                height: parent.height
                                width: {
                                    var min = 20;
                                    var max = 150;
                                    var g = Services.NightlightService.currentGamma;
                                    var clamped = Math.max(min, Math.min(max, g));
                                    var percent = (clamped - min) / (max - min);
                                    return percent * parent.width;
                                }
                                color: Theme.Theme.accent
                                radius: 3
                            }
                        }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            color: Theme.Theme.text
                            border.color: Theme.Theme.background
                            border.width: 2
                            anchors.verticalCenter: parent.verticalCenter

                            x: {
                                var min = 20;
                                var max = 150;
                                var g = Services.NightlightService.currentGamma;
                                var clamped = Math.max(min, Math.min(max, g));
                                var percent = (clamped - min) / (max - min);
                                return percent * (parent.width - width);
                            }

                            Behavior on x {
                                enabled: !dashGammaSliderMouse.dragActive
                                NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                            }
                        }

                        MouseArea {
                            id: dashGammaSliderMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            property bool dragActive: false

                            onPressed: {
                                dragActive = true;
                                updateGamma(mouse);
                            }
                            onPositionChanged: {
                                if (dragActive) updateGamma(mouse);
                            }
                            onReleased: dragActive = false;
                            onCanceled: dragActive = false;

                            function updateGamma(mouse) {
                                var min = 20;
                                var max = 150;
                                var percent = Math.max(0, Math.min(1, mouse.x / width));
                                var gamma = Math.round(min + percent * (max - min));
                                Services.NightlightService.setGamma(gamma);
                            }
                        }
                    }
                }
            }
        }
    }
}
