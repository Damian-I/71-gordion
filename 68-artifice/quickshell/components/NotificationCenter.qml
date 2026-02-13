import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: notificationCenter
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell-notification-center"
    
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
        onClicked: notificationCenter.visible = false
    }
    
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            notificationCenter.visible = false;
        }
    }
    
    property var notifications: []
    
    // Center positioned at top right-ish (mirroring calendar or custom position)
    // Calendar is top center. Let's put this top right, under the bell.
    // Actually, user said "same style as the calendar". Calendar is centered.
    // Let's stick to consistent positioning or where it makes sense.
    // Since it's a "center", maybe right side is better for notifications.
    // I'll adhere to the "PanelWindow" structure which fills the screen and positions a child rect.
    
    Rectangle {
        id: centerRect
        // Align to top right area where bell usually is, or center if preferred.
        // Calendar uses: anchors.horizontalCenter: parent.horizontalCenter
        // Let's use right alignment for notifications.
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingLarge
        y: theme.spacingSmall
        
        width: theme.calendarWidth // Use same width as calendar for consistency
        height: theme.calendarHeight // Same height
        
        color: theme.background
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: 1
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            spacing: theme.spacingMedium
            
            // Header
            Text {
                text: "Notifications"
                color: theme.text
                font.pixelSize: theme.fontSizeLarge
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            // List
            ListView {
                width: parent.width
                height: parent.height - theme.fontSizeLarge - theme.spacingMedium
                clip: true
                spacing: theme.spacingMedium
                
                model: notificationCenter.notifications
                
                delegate: Rectangle {
                    width: ListView.view.width
                    height: theme.notificationHeight
                    color: theme.surface
                    radius: theme.radiusMedium
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: theme.spacingMedium
                        spacing: theme.spacingMedium
                        
                        // Icon placeholder
                        Rectangle {
                            width: 48
                            height: 48
                            color: theme.surfaceVariant
                            radius: theme.radiusSmall
                            
                            Text {
                                anchors.centerIn: parent
                                text: modelData.appName ? modelData.appName.charAt(0).toUpperCase() : "N"
                                color: theme.text
                                font.pixelSize: 20
                                font.bold: true
                            }
                        }
                        
                        Column {
                            width: parent.width - 68
                            spacing: theme.spacingSmall
                            anchors.verticalCenter: parent.verticalCenter
                            
                            Text {
                                text: modelData.summary || "Notification"
                                color: theme.text
                                font.pixelSize: theme.fontSizeMedium
                                font.bold: true
                                elide: Text.ElideRight
                                width: parent.width
                            }
                            
                            Text {
                                text: modelData.body || ""
                                color: theme.textSecondary
                                font.pixelSize: theme.fontSizeNormal
                                wrapMode: Text.WordWrap
                                width: parent.width
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
                
                // Placeholder for empty state
                Text {
                    visible: notificationCenter.notifications.length === 0
                    anchors.centerIn: parent
                    text: "No notifications"
                    color: theme.textMuted
                    font.pixelSize: theme.fontSizeMedium
                }
            }
        }
    }
}
