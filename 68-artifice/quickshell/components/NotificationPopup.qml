import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: notificationPopup
    
    property var notifications: []
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notification"
    
    anchors {
        top: true
        right: true
    }
    
    implicitWidth: 400
    implicitHeight: Math.min(notifications.length * 110 + 20, 400)
    
    color: "transparent"
    
    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10
        
        Repeater {
            model: notificationPopup.notifications
            
            Rectangle {
                width: 380
                height: 100
                color: "#1e1e2e"
                radius: 8
                border.color: "#313244"
                border.width: 1
                
                Row {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10
                    
                    Rectangle {
                        width: 48
                        height: 48
                        color: "#45475a"
                        radius: 4
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.appName ? modelData.appName.charAt(0).toUpperCase() : "N"
                            color: "#cdd6f4"
                            font.pixelSize: 20
                            font.bold: true
                        }
                    }
                    
                    Column {
                        width: parent.width - 68
                        spacing: 5
                        
                        Text {
                            text: modelData.summary || "Notification"
                            color: "#cdd6f4"
                            font.pixelSize: 14
                            font.bold: true
                            elide: Text.ElideRight
                            width: parent.width
                        }
                        
                        Text {
                            text: modelData.body || ""
                            color: "#a6adc8"
                            font.pixelSize: 12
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
