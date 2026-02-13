import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: notificationPopup
    
    property var notifications: []
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notification"
    
    anchors {
        top: true
        right: true
    }
    
    implicitWidth: theme.notificationWidth + 20
    implicitHeight: Math.min(notifications.length * (theme.notificationHeight + theme.spacingMedium) + 20, 400)
    
    color: "transparent"
    
    Column {
        anchors.fill: parent
        anchors.margins: theme.spacingMedium
        spacing: theme.spacingMedium
        
        Repeater {
            model: notificationPopup.notifications
            
            Rectangle {
                width: theme.notificationWidth
                height: theme.notificationHeight
                color: theme.background
                radius: theme.radiusLarge
                border.color: theme.border
                border.width: theme.borderWidth
                
                Row {
                    anchors.fill: parent
                    anchors.margins: theme.spacingMedium
                    spacing: theme.spacingMedium
                    
                    Rectangle {
                        width: theme.iconSize
                        height: theme.iconSize
                        color: theme.surfaceVariant
                        radius: theme.radiusSmall
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.appName ? modelData.appName.charAt(0).toUpperCase() : "N"
                            color: theme.text
                            font.pixelSize: theme.iconFontSize
                            font.bold: true
                        }
                    }
                    
                    Column {
                        width: parent.width - 68
                        spacing: theme.spacingSmall
                        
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
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
