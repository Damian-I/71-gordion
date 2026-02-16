import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import ".." as Root

PanelWindow {
    id: dashboardPopup
    
    // Signals
    signal wallpaperSelected(string path)

    Root.Theme { id: theme }
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-dashboard"
    
    // Position: Top Center, below bar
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
        onPressed: dashboardPopup.visible = false
        z: -1
    }
    
    // Main Dashboard Rectangle
    Rectangle {
        id: dashboardRect
        anchors.horizontalCenter: parent.horizontalCenter
        y: theme.spacingSmall
        
        width: theme.dashboardWidth
        height: theme.dashboardHeight
        
        color: theme.background
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            spacing: theme.spacingMedium
            
            // Tab Bar
            RowLayout {
                Layout.fillWidth: true
                spacing: theme.spacingMedium
                
                Repeater {
                    model: ["Overview", "Wallpapers"]
                    
                    Rectangle {
                        Layout.fillWidth: true
                        height: theme.headerHeight
                        color: stackLayout.currentIndex === index ? theme.surfaceVariant : "transparent"
                        radius: theme.radiusMedium
                        border.color: hoverHandler.hovered ? theme.surfaceVariant : "transparent"
                        
                        HoverHandler { id: hoverHandler }
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: stackLayout.currentIndex === index ? theme.primary : theme.text
                            font.bold: stackLayout.currentIndex === index
                            font.pixelSize: theme.fontSizeMedium
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: stackLayout.currentIndex = index
                        }
                    }
                }
            }
            
            // Content Area
            StackLayout {
                id: stackLayout
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: 0
                
                onCurrentIndexChanged: {
                    if (currentIndex === 1 && wallpaperModel.count === 0) {
                         listProcess.running = true;
                         getConfigProcess.running = true;
                    }
                }
                
                // Index 0: Overview (Calendar)
                Item {
                    id: overviewTab
                    
                    Column {
                        anchors.centerIn: parent
                        spacing: theme.spacingLarge

                        // Clock Component
                        Rectangle {
                            width: theme.calendarWidth + theme.spacingLarge * 2
                            height: clockColumn.height + theme.spacingLarge * 2
                            color: theme.surface
                            radius: theme.radiusLarge
                            border.color: theme.border
                            border.width: theme.borderWidth
                            
                            Column {
                                id: clockColumn
                                anchors.centerIn: parent
                                spacing: theme.spacingSmall
                                
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatTime(new Date(), "hh:mm")
                                    color: theme.text
                                    font.pixelSize: theme.fontSizeClock
                                    font.bold: true
                                }
                                
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(new Date(), "dddd, MMMM d")
                                    color: theme.textSecondary
                                    font.pixelSize: theme.fontSizeDate
                                }
                            }
                        }

                        // Calendar Component
                        Rectangle {
                            width: theme.calendarWidth + theme.spacingLarge * 2
                            height: calendarColumn.height + theme.spacingLarge * 2
                            color: theme.surface
                            radius: theme.radiusLarge
                            border.color: theme.border
                            border.width: theme.borderWidth
                            
                            Column {
                                id: calendarColumn
                                anchors.centerIn: parent
                                width: theme.calendarWidth
                                spacing: theme.spacingMedium
                                
                                // Calendar Header
                                Row {
                                    id: headerRow
                                    width: parent.width
                                    height: theme.calendarHeaderHeight

                                    property date currentDate: new Date()
                                    
                                    Rectangle {
                                        width: theme.calendarHeaderWidth
                                        height: theme.calendarHeaderHeight
                                        radius: theme.radiusSmall
                                        color: prevMouseArea.containsMouse ? theme.hover : "transparent"
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "‹"
                                            color: theme.text
                                            font.pixelSize: theme.fontSizeLarge
                                        }
                                        
                                        MouseArea {
                                            id: prevMouseArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                var newDate = new Date(headerRow.currentDate);
                                                newDate.setMonth(newDate.getMonth() - 1);
                                                headerRow.currentDate = newDate;
                                            }
                                        }
                                    }
                                    
                                    Text {
                                        width: parent.width - theme.calendarHeaderHeight * 2
                                        height: theme.calendarHeaderHeight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        
                                        color: theme.text
                                        font.pixelSize: theme.fontSizeLarge
                                        font.bold: true
                                        
                                        text: {
                                            var months = ["January", "February", "March", "April", "May", "June",
                                                         "July", "August", "September", "October", "November", "December"];
                                            return months[headerRow.currentDate.getMonth()] + " " + headerRow.currentDate.getFullYear();
                                        }
                                    }
                                    
                                    Rectangle {
                                        width: theme.calendarHeaderWidth
                                        height: theme.calendarHeaderHeight
                                        radius: theme.radiusSmall
                                        color: nextMouseArea.containsMouse ? theme.hover : "transparent"
                                        
                                        Text {
                                            anchors.centerIn: parent
                                            text: "›"
                                            color: theme.text
                                            font.pixelSize: theme.fontSizeLarge
                                        }
                                        
                                        MouseArea {
                                            id: nextMouseArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                var newDate = new Date(headerRow.currentDate);
                                                newDate.setMonth(newDate.getMonth() + 1);
                                                headerRow.currentDate = newDate;
                                            }
                                        }
                                    }
                                }
                                
                                Grid {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    columns: 7
                                    spacing: 2
                                    
                                    Repeater {
                                        model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                                        
                                        Text {
                                            width: theme.calendarDayWidth
                                            height: theme.calendarDayHeight
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                            
                                            text: modelData
                                            color: theme.textMuted
                                            font.pixelSize: theme.fontSizeSmall
                                        }
                                    }
                                }
                                
                                Grid {
                                    id: calendarGrid
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    columns: 7
                                    spacing: theme.calendarGridSpacing
                                    
                                    Repeater {
                                        model: 42
                                        
                                        Rectangle {
                                            property var dateInfo: {
                                                var year = headerRow.currentDate.getFullYear();
                                                var month = headerRow.currentDate.getMonth();
                                                
                                                var firstDay = new Date(year, month, 1);
                                                var startDay = firstDay.getDay();
                                                // Adjust for Monday start: 0 (Sun) becomes 6, 1 (Mon) becomes 0, etc.
                                                startDay = (startDay + 6) % 7;
                                                
                                                var daysInMonth = new Date(year, month + 1, 0).getDate();
                                                var daysInPrevMonth = new Date(year, month, 0).getDate();
                                                
                                                var day = index - startDay + 1;
                                                
                                                var displayDay = day;
                                                var isCurrentMonth = true;
                                                
                                                if (day <= 0) {
                                                    displayDay = daysInPrevMonth + day;
                                                    isCurrentMonth = false;
                                                } else if (day > daysInMonth) {
                                                    displayDay = day - daysInMonth;
                                                    isCurrentMonth = false;
                                                }
                                                
                                                var today = new Date();
                                                var isToday = isCurrentMonth && day === today.getDate() && 
                                                        month === today.getMonth() &&
                                                        year === today.getFullYear();
                                                
                                                return {
                                                    day: displayDay,
                                                    isCurrentMonth: isCurrentMonth,
                                                    isToday: isToday
                                                };
                                            }
                                            
                                            width: theme.calendarDayWidth
                                            height: theme.calendarDayHeight
                                            radius: theme.radiusSmall
                                            
                                            color: dateInfo.isToday ? theme.primary : 
                                                   (dayMouseArea.containsMouse && dateInfo.isCurrentMonth ? theme.hover : "transparent")
                                            
                                            Text {
                                                anchors.centerIn: parent
                                                text: dateInfo.day
                                                color: dateInfo.isToday ? theme.primaryText : 
                                                       (dateInfo.isCurrentMonth ? theme.text : theme.textMuted)
                                                font.pixelSize: theme.fontSizeNormal
                                                font.bold: dateInfo.isToday
                                            }
                                            
                                            MouseArea {
                                                id: dayMouseArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                enabled: dateInfo.isCurrentMonth
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Index 1: Wallpapers
                Item {
                    id: wallpaperTab
                    
                    // Shuffle Controls
                    RowLayout {
                        id: shuffleControls
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: theme.spacingMedium
                        
                        Text {
                            text: "Shuffle:"
                            color: theme.text
                            font.pixelSize: theme.fontSizeMedium
                            verticalAlignment: Text.AlignVCenter
                        }

                        CheckBox {
                            id: shuffleSwitch
                            checked: false
                            onCheckedChanged: {
                                if (checked !== dashboardPopup.shuffleEnabled) { // Avoid loop
                                    setConfigProcess.command = ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--set-shuffle", checked ? "true" : "false"]
                                    setConfigProcess.running = true
                                    dashboardPopup.shuffleEnabled = checked
                                }
                            }
                            
                            indicator: Rectangle {
                                implicitWidth: 20
                                implicitHeight: 20
                                x: shuffleSwitch.leftPadding
                                y: parent.height / 2 - height / 2
                                radius: 4
                                color: shuffleSwitch.down ? theme.surfaceVariant : theme.surface
                                border.color: shuffleSwitch.checked ? theme.primary : theme.border
                                border.width: 1
                                
                                Rectangle {
                                    width: 10
                                    height: 10
                                    anchors.centerIn: parent
                                    radius: 2
                                    color: theme.primary
                                    visible: shuffleSwitch.checked
                                }
                            }
                        }
                        
                        Item { width: theme.spacingLarge; height: 1 }

                        Text {
                            text: "Interval (min):"
                            color: theme.text
                            font.pixelSize: theme.fontSizeMedium
                            verticalAlignment: Text.AlignVCenter
                        }

                        SpinBox {
                            id: intervalSpinBox
                            from: 1
                            to: 60 * 24 // Max 24 hours
                            value: 15
                            stepSize: 1
                            editable: true
                            onValueChanged: {
                                if (value !== dashboardPopup.shuffleInterval) { // Avoid loop
                                    setConfigProcess.command = ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--set-interval", value]
                                    setConfigProcess.running = true
                                    dashboardPopup.shuffleInterval = value
                                }
                            }

                            contentItem: TextInput {
                                z: 2
                                text: intervalSpinBox.textFromValue(intervalSpinBox.value, intervalSpinBox.locale)
                                font: intervalSpinBox.font
                                color: theme.text
                                selectionColor: theme.primary
                                selectedTextColor: theme.text
                                horizontalAlignment: Qt.AlignHCenter
                                verticalAlignment: Qt.AlignVCenter
                                readOnly: !intervalSpinBox.editable
                                validator: intervalSpinBox.validator
                                inputMethodHints: Qt.ImhDigitsOnly
                            }

                            background: Rectangle {
                                implicitWidth: 100
                                implicitHeight: 30
                                color: theme.surface
                                border.color: theme.border
                                border.width: 1
                                radius: theme.radiusSmall
                            }
                        }
                    }

                    Text {
                        text: "Select Wallpaper"
                        font.pixelSize: theme.fontSizeLarge
                        font.bold: true
                        color: theme.text
                        anchors.top: shuffleControls.bottom
                        anchors.topMargin: theme.spacingMedium
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    
                    GridView {
                        id: wallpaperGrid
                        anchors.top: shuffleControls.bottom
                        anchors.topMargin: 50
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        
                        clip: true
                        cellWidth: theme.wallpaperGridSize
                        cellHeight: theme.wallpaperGridSize
                        
                        model: ListModel { id: wallpaperModel }
                        
                        delegate: Item {
                            width: wallpaperGrid.cellWidth
                            height: wallpaperGrid.cellHeight
                            
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: theme.spacingSmall
                                color: "transparent"
                                border.color: hoverHandler.hovered ? theme.primary : "transparent"
                                border.width: 2 // Highlight should be visible
                                radius: theme.radiusMedium
                                
                                HoverHandler { id: hoverHandler }
                                
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 2 // Inner padding
                                    source: "file://" + modelData
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize.width: 200
                                    sourceSize.height: 200
                                    
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            setWallpaperProcess.command = ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "set", modelData];
                                            setWallpaperProcess.running = true;
                                            dashboardPopup.wallpaperSelected(modelData);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    Process {
                        id: listProcess
                        command: ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "list"]
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    var items = JSON.parse(data);
                                    wallpaperModel.clear();
                                    items.forEach(item => wallpaperModel.append({modelData: item}));
                                } catch(e) {
                                    console.log("Error parsing wallpaper list:", e);
                                }
                            }
                        }
                    }

                    Process {
                        id: getConfigProcess
                        command: ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "config", "--get"]
                        stdout: SplitParser {
                            onRead: data => {
                                try {
                                    var config = JSON.parse(data);
                                    dashboardPopup.shuffleEnabled = config.shuffle;
                                    dashboardPopup.shuffleInterval = config.shuffle_interval;
                                    
                                    // Update UI WITHOUT triggering onCheckedChanged loop
                                    shuffleSwitch.checked = config.shuffle;
                                    intervalSpinBox.value = config.shuffle_interval;
                                    
                                } catch(e) {
                                    console.log("Error parsing config:", e);
                                }
                            }
                        }
                    }
                    
                    Process {
                        id: setWallpaperProcess
                    }

                    Process {
                        id: setConfigProcess
                    }
                }
            }
        }
    }
    
    property bool shuffleEnabled: false
    property int shuffleInterval: 15
    
    Timer {
        id: shuffleTimer
        interval: dashboardPopup.shuffleInterval * 60 * 1000 // minutes to ms
        running: dashboardPopup.shuffleEnabled
        repeat: true
        triggeredOnStart: false
        onTriggered: {
            if (wallpaperModel.count > 0) {
                var randomIndex = Math.floor(Math.random() * wallpaperModel.count);
                var randomWallpaper = wallpaperModel.get(randomIndex).modelData;
                
                setWallpaperProcess.command = ["python3", Qt.resolvedUrl("../scripts/wallpaper_manager.py").toString().replace("file://", ""), "set", randomWallpaper];
                setWallpaperProcess.running = true;
                dashboardPopup.wallpaperSelected(randomWallpaper);
                console.log("Shuffle: Set random wallpaper: " + randomWallpaper);
            }
        }
    }
    
    onVisibleChanged: {
        if (visible && stackLayout.currentIndex === 1 && wallpaperModel.count === 0) {
             listProcess.running = true;
             getConfigProcess.running = true;
        }
    }
}
