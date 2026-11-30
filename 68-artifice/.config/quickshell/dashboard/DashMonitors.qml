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

    function isPrimary(m) {
        return m && m.output === Services.MonitorService.primaryOutput;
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

    function rectanglesOverlap(x, y, width, height, ignoreOutput) {
        var list = Services.MonitorService.monitorList;
        for (var i = 0; i < list.length; i++) {
            var other = list[i];
            if (other.output === ignoreOutput) continue;
            var ox = getMonitorX(other);
            var oy = getMonitorY(other);
            if (x < ox + getMonitorWidth(other) && x + width > ox &&
                y < oy + getMonitorHeight(other) && y + height > oy) {
                return true;
            }
        }
        return false;
    }

    function monitorContactCount(x, y, width, height, ignoreOutput) {
        var list = Services.MonitorService.monitorList;
        var count = 0;
        for (var i = 0; i < list.length; i++) {
            var other = list[i];
            if (other.output === ignoreOutput) continue;
            var ox = getMonitorX(other);
            var oy = getMonitorY(other);
            var ow = getMonitorWidth(other);
            var oh = getMonitorHeight(other);

            var touchesSide = (x === ox + ow || x + width === ox) && y < oy + oh && y + height > oy;
            var touchesTopBottom = (y === oy + oh || y + height === oy) && x < ox + ow && x + width > ox;
            if (touchesSide || touchesTopBottom) count++;
        }
        return count;
    }

    // Placements flush against one monitor, with edge/center alignments on the
    // other axis. Every candidate shares an edge with `other` and overlaps none.
    function flushCandidates(monitor, other, requestedX, requestedY, startX, startY) {
        var w = getMonitorWidth(monitor);
        var h = getMonitorHeight(monitor);
        var ox = getMonitorX(other);
        var oy = getMonitorY(other);
        var ow = getMonitorWidth(other);
        var oh = getMonitorHeight(other);
        var xAlignments = [ox, ox + ow - w, ox + (ow - w) / 2, startX, requestedX];
        var yAlignments = [oy, oy + oh - h, oy + (oh - h) / 2, startY, requestedY];
        var candidates = [];

        function add(x, y) {
            x = Math.round(x);
            y = Math.round(y);
            for (var i = 0; i < candidates.length; i++) {
                if (candidates[i].x === x && candidates[i].y === y) return;
            }
            if (rectanglesOverlap(x, y, w, h, monitor.output)) return;
            candidates.push({ x: x, y: y, source: other.output });
        }

        var sideXs = [ox - w, ox + ow];
        for (var xi = 0; xi < sideXs.length; xi++) {
            for (var ya = 0; ya < yAlignments.length; ya++) {
                var cy = yAlignments[ya];
                if (cy + h > oy && cy < oy + oh) add(sideXs[xi], cy);
            }
        }

        var sideYs = [oy - h, oy + oh];
        for (var yi = 0; yi < sideYs.length; yi++) {
            for (var xa = 0; xa < xAlignments.length; xa++) {
                var cx = xAlignments[xa];
                if (cx + w > ox && cx < ox + ow) add(cx, sideYs[yi]);
            }
        }

        return candidates;
    }

    function snapMonitorPosition(monitor, requestedX, requestedY, startX, startY) {
        var list = Services.MonitorService.monitorList;
        var w = getMonitorWidth(monitor);
        var h = getMonitorHeight(monitor);
        var candidates = [];
        var i;

        for (i = 0; i < list.length; i++) {
            if (list[i].output === monitor.output) continue;
            candidates = candidates.concat(
                flushCandidates(monitor, list[i], requestedX, requestedY, startX, startY)
            );
        }

        function distanceTo(candidate) {
            var dx = candidate.x - requestedX;
            var dy = candidate.y - requestedY;
            return Math.sqrt(dx * dx + dy * dy);
        }

        function score(candidate) {
            var distance = distanceTo(candidate);
            if (distance > 180) return distance;
            var contacts = monitorContactCount(candidate.x, candidate.y, w, h, monitor.output);
            return distance - contacts * 180;
        }

        function bestFrom(pool, maxDistance) {
            var best = null;
            var bestScore = Infinity;
            var bestDistance = Infinity;
            for (var j = 0; j < pool.length; j++) {
                var candidate = pool[j];
                if (maxDistance >= 0 && distanceTo(candidate) > maxDistance) continue;

                var candidateScore = score(candidate);
                var distance = distanceTo(candidate);
                if (candidateScore < bestScore ||
                    (candidateScore === bestScore && distance < bestDistance)) {
                    best = candidate;
                    bestScore = candidateScore;
                    bestDistance = distance;
                }
            }
            return best;
        }

        // Prefer a zero-gap snap to the primary monitor while it is nearby.
        // Candidates that also touch another monitor score better, so a corner
        // placement wins when the dragged monitor reaches both edges.
        var snapRange = Math.max(240, Math.round(Math.max(w, h) * 0.5));
        var primaryOutput = Services.MonitorService.primaryOutput;
        var primaryCandidates = [];
        if (primaryOutput) {
            for (i = 0; i < candidates.length; i++) {
                if (candidates[i].source === primaryOutput) {
                    primaryCandidates.push(candidates[i]);
                }
            }
        }

        var best = bestFrom(primaryCandidates, snapRange);
        if (!best) best = bestFrom(candidates, snapRange);
        if (!best) best = bestFrom(candidates, -1);
        if (!best) return { x: startX, y: startY };
        return { x: best.x, y: best.y };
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
                id: layoutContainer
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
                        
                        x: (actualX + dragArea.dragOffsetX - layoutCanvas.minX) * layoutCanvas.visualScale
                        y: (actualY + dragArea.dragOffsetY - layoutCanvas.minY) * layoutCanvas.visualScale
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

                        Text {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.margins: Theme.Theme.spacingSmall
                            text: "PRIMARY"
                            color: Theme.Theme.primary
                            font.bold: true
                            font.pixelSize: Theme.Theme.fontSizeCaption
                            visible: monitorsTab.isPrimary(modelData)
                        }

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
                            id: dragArea
                            anchors.fill: parent

                            property real dragStartX: 0
                            property real dragStartY: 0
                            property real monitorStartX: 0
                            property real monitorStartY: 0
                            property real dragOffsetX: 0
                            property real dragOffsetY: 0
                            property bool dragging: false
                            property bool dragMoved: false
                            property bool pendingApply: false
                            property int pendingX: 0
                            property int pendingY: 0

                            Connections {
                                target: Services.MonitorService
                                function onMonitorListChanged() {
                                    if (!dragArea.pendingApply || dragArea.dragging) return;
                                    if (getMonitorX(modelData) === dragArea.pendingX &&
                                        getMonitorY(modelData) === dragArea.pendingY) {
                                        dragArea.dragOffsetX = 0;
                                        dragArea.dragOffsetY = 0;
                                        dragArea.pendingApply = false;
                                    }
                                }
                            }

                            function moveCenterTo(pos) {
                                var rectX = pos.x - layoutContainer.x - monitorRect.width / 2;
                                var rectY = pos.y - layoutContainer.y - monitorRect.height / 2;
                                dragOffsetX = rectX / layoutCanvas.visualScale + layoutCanvas.minX - getMonitorX(modelData);
                                dragOffsetY = rectY / layoutCanvas.visualScale + layoutCanvas.minY - getMonitorY(modelData);
                            }

                            function finishDrag() {
                                if (!dragging) return;
                                dragging = false;

                                if (!dragMoved) {
                                    dragOffsetX = 0;
                                    dragOffsetY = 0;
                                    return;
                                }

                                var targetX = monitorStartX + Math.round(dragOffsetX);
                                var targetY = monitorStartY + Math.round(dragOffsetY);

                                var snapped = monitorsTab.snapMonitorPosition(
                                    modelData, targetX, targetY, monitorStartX, monitorStartY
                                );
                                targetX = snapped.x;
                                targetY = snapped.y;

                                var posStr = targetX + "x" + targetY;
                                if (targetX === monitorStartX && targetY === monitorStartY) {
                                    dragOffsetX = 0;
                                    dragOffsetY = 0;
                                    return;
                                }

                                dragOffsetX = targetX - monitorStartX;
                                dragOffsetY = targetY - monitorStartY;
                                pendingX = targetX;
                                pendingY = targetY;
                                pendingApply = true;

                                console.log("[DashMonitors] Position set (overlap resolved):", modelData.output, posStr);
                                Services.MonitorService.setMonitor(modelData.output, modelData.mode, posStr, modelData.scale, modelData.transform);
                            }

                            onPressed: (mouse) => {
                                selectedMonitor = modelData;
                                if (pendingApply) {
                                    dragging = false;
                                    return;
                                }

                                var pos = mapToItem(layoutCanvas, mouse.x, mouse.y);
                                dragStartX = pos.x;
                                dragStartY = pos.y;
                                monitorStartX = getMonitorX(modelData);
                                monitorStartY = getMonitorY(modelData);
                                dragOffsetX = 0;
                                dragOffsetY = 0;
                                dragMoved = false;
                                dragging = true;
                            }

                            onPositionChanged: (mouse) => {
                                if (!dragging) return;
                                var pos = mapToItem(layoutCanvas, mouse.x, mouse.y);
                                if (!dragMoved &&
                                    Math.abs(pos.x - dragStartX) + Math.abs(pos.y - dragStartY) < 2) {
                                    return;
                                }
                                dragMoved = true;
                                moveCenterTo(pos);
                            }

                            onReleased: finishDrag()
                            onCanceled: finishDrag()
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

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.Theme.spacingMedium

                    Text {
                        text: "Primary monitor:"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeMedium
                    }

                    Text {
                        text: monitorsTab.isPrimary(selectedMonitor) ? "Yes (0x0)" : (Services.MonitorService.primaryOutput || "None")
                        color: monitorsTab.isPrimary(selectedMonitor) ? Theme.Theme.primary : Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeMedium
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "Set as Primary"
                        enabled: selectedMonitor && selectedMonitor.active && !monitorsTab.isPrimary(selectedMonitor)
                        onClicked: Services.MonitorService.setPrimary(selectedMonitor.output)

                        background: Rectangle {
                            implicitWidth: 110
                            implicitHeight: Theme.Theme.buttonHeight
                            color: parent.down ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                            radius: Theme.Theme.radiusSmall
                            border.color: parent.enabled ? Theme.Theme.primary : Theme.Theme.border
                            border.width: 1
                        }

                        contentItem: Text {
                            text: parent.text
                            color: parent.enabled ? Theme.Theme.text : Theme.Theme.textMuted
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: Theme.Theme.fontSizeMedium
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
