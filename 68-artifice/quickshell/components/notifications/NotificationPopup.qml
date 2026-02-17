import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../" as Root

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
    
    implicitWidth: theme.notificationPopupWidth
    implicitHeight: Math.max(20, Math.min(notifications.count * (theme.notificationHeight + theme.spacingMedium) + 20, theme.notificationPopupMaxHeight))
    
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
            
            Item {
                id: notificationDelegate
                width: theme.notificationWidth
                height: theme.notificationHeight
                
                property real swipeOpacity: 1.0 - (Math.abs(mainRect.x) / width)

                Rectangle {
                    id: mainRect
                    width: parent.width
                    height: parent.height
                    color: theme.background
                    radius: theme.radiusLarge
                    border.color: theme.border
                    border.width: theme.borderWidth
                    clip: true
                    opacity: notificationDelegate.swipeOpacity
                    
                    Behavior on x {
                        enabled: !dragArea.drag.active
                        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                    }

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
                            paused: notificationPopup.stackHovered || dragArea.drag.active
                            onFinished: notificationPopup.dismiss(notifId)
                        }
                    }

                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        drag.target: mainRect
                        drag.axis: Drag.XAxis
                        drag.minimumX: 0
                        drag.maximumX: mainRect.width
                        
                        onReleased: {
                            if (mainRect.x > mainRect.width / 3) {
                                notificationPopup.dismiss(notifId)
                            } else {
                                mainRect.x = 0
                            }
                        }

                        onDoubleClicked: notificationPopup.dismiss(notifId)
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

                    // Close Button
                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 8
                        width: 20
                        height: 20
                        radius: 10
                        color: closeMouse.containsMouse ? theme.surfaceVariant : "transparent"
                        visible: notificationPopup.stackHovered
                        
                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: theme.textMuted
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: notificationPopup.dismiss(notifId)
                        }
                    }
                }
            }
        }
    }
}
