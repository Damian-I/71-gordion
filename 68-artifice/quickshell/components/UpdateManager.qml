import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: updateManager
    
    visible: false
    
    property var updates: []
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-update-manager"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Close on click outside or escape
    MouseArea {
        anchors.fill: parent
        onPressed: updateManager.visible = false
    }
    
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            updateManager.visible = false;
        }
    }
    
    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingLarge * 5 // Positioned left of clipboard/tray area
        y: theme.spacingSmall
        
        width: 400
        height: 500
        
        color: theme.background
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingMedium
            spacing: theme.spacingMedium
            
            // Header
            Text {
                text: "Available Updates (" + updateManager.updates.length + ")"
                color: theme.text
                font.pixelSize: theme.fontSizeLarge
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            // List
            ListView {
                id: updateList
                width: parent.width
                height: parent.height - y - theme.buttonHeight - theme.spacingMedium * 2
                clip: true
                spacing: theme.spacingSmall
                
                model: updateManager.updates
                
                delegate: Rectangle {
                    width: ListView.view.width
                    height: 50
                    color: delegateMouseArea.containsMouse ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusMedium
                    
                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                    }
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: theme.spacingSmall
                        spacing: theme.spacingMedium
                        
                        // Package Icon
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰏗"
                            color: theme.primary
                            font.pixelSize: 20
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 40
                            
                            Text {
                                text: modelData.name
                                color: theme.text
                                font.pixelSize: theme.fontSizeNormal
                                font.bold: true
                            }
                            
                            Text {
                                text: modelData.old_ver + " -> " + modelData.new_ver
                                color: theme.textMuted
                                font.pixelSize: theme.fontSizeSmall
                            }
                        }
                    }
                }
                
                Text {
                    visible: updateList.count === 0
                    anchors.centerIn: parent
                    text: "System is up to date"
                    color: theme.textMuted
                    font.pixelSize: theme.fontSizeMedium
                }
            }
            
            // Update Button
            Rectangle {
                width: parent.width
                height: theme.buttonHeight
                color: updateManager.updates.length > 0 ? theme.primary : theme.surfaceVariant
                radius: theme.radiusMedium
                
                Text {
                    anchors.centerIn: parent
                    text: "Update All"
                    color: updateManager.updates.length > 0 ? theme.primaryText : theme.textMuted
                    font.bold: true
                }
                
                MouseArea {
                    anchors.fill: parent
                    enabled: updateManager.updates.length > 0
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        // Future: trigger update in terminal
                        console.log("Update all clicked")
                    }
                }
            }
        }
    }
}
