import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: notificationPopup
    
    property var notifications: []
    signal dismiss(int id)
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notification"
    
    anchors {
        top: true
        right: true
    }
    
    implicitWidth: theme.notificationWidth + 20
    implicitHeight: Math.max(20, Math.min(notifications.count * (theme.notificationHeight + theme.spacingMedium) + 20, 800))
    
    property bool stackHovered: stackHoverArea.containsMouse
    
    color: "transparent"
    
    MouseArea {
        id: stackHoverArea
        anchors.fill: parent
        hoverEnabled: true
    }
    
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
                clip: true
                layer.enabled: true
                
                Rectangle {
                    id: progressBar
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    height: 2
                    color: theme.accent
                    
                    NumberAnimation on width {
                        id: widthAnim
                        from: theme.notificationWidth
                        to: 0
                        duration: 5000
                        paused: notificationPopup.stackHovered
                        onFinished: notificationPopup.dismiss(notifId)
                    }
                }

                MouseArea {
                    id: clickArea
                    anchors.fill: parent
                    onClicked: notificationPopup.dismiss(notifId)
                }
                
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
                            text: appName ? appName.charAt(0).toUpperCase() : "N"
                            color: theme.text
                            font.pixelSize: theme.iconFontSize
                            font.bold: true
                        }
                    }
                    
                    Column {
                        width: parent.width - 68
                        spacing: theme.spacingSmall
                        
                        Text {
                            text: summary || "Notification"
                            color: theme.text
                            font.pixelSize: theme.fontSizeMedium
                            font.bold: true
                            elide: Text.ElideRight
                            width: parent.width
                        }
                        
                        Text {
                            text: body || ""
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
