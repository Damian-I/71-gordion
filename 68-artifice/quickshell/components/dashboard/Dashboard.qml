import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "../../" as Root
import "../" as Components
// import "DashboardCalendarView.qml" as CalendarView



PanelWindow {
    id: dashboardPopup
    
    // Signals
    signal wallpaperSelected(string path)

    // External State
    property bool shuffleEnabled: false
    property int shuffleInterval: 15
    property var wallpapers: []
    
    signal requestSetShuffle(bool enabled)
    signal requestSetInterval(int interval)
    signal requestSetWallpaper(string path)
    signal requestRefreshWallpapers()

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
                
                // Index 0: Overview (Calendar)
                Item {
                    id: overviewTab
                    
                        //Components.DashDateTime {}
                        
                        Loader {
                            anchors.centerIn: parent
                            source: "DashCalendar.qml"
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
                            checked: dashboardPopup.shuffleEnabled
                            onToggled: dashboardPopup.requestSetShuffle(checked)
                            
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
                            value: dashboardPopup.shuffleInterval
                            stepSize: 1
                            editable: true
                            onValueModified: dashboardPopup.requestSetInterval(value)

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
                        
                        Item { width: theme.spacingLarge; height: 1 }

                        Button {
                            text: "Refresh"
                            onClicked: dashboardPopup.requestRefreshWallpapers()
                            
                            background: Rectangle {
                                implicitWidth: 80
                                implicitHeight: 30
                                color: parent.down ? theme.surfaceVariant : theme.surface
                                radius: theme.radiusSmall
                                border.color: theme.border
                                border.width: 1
                            }
                            contentItem: Text {
                                text: parent.text
                                color: theme.text
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.pixelSize: theme.fontSizeMedium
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
                        
                        model: dashboardPopup.wallpapers
                        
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
                                            dashboardPopup.requestSetWallpaper(modelData);
                                            dashboardPopup.wallpaperSelected(modelData);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
