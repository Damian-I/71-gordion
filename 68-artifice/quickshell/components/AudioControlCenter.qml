import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }
    
    id: audioControlCenter
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-audio-control"
    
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
        onPressed: audioControlCenter.visible = false
        z: -1
    }
    
    Rectangle {
        id: centerRect
        // Align near the volume icon (right side)
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingSmall
        // Positioned below the bar (handled by layer top + margin, but let's be explicit with y)
        y: theme.spacingSmall 
        
        width: theme.popupWidth
        height: 400 // Shorter than notification center
        
        color: theme.popupBackground
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            spacing: theme.spacingLarge
            
            // Header
            Text {
                text: "Audio Control"
                color: theme.text
                font.pixelSize: 24
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }
            
            // Output Section
            Column {
                width: parent.width
                spacing: theme.spacingMedium
                
                Text {
                    text: "Output"
                    color: theme.textSecondary
                    font.bold: true
                    font.pixelSize: theme.fontSizeMedium
                }
                
                // Mock Output Device
                Rectangle {
                    width: parent.width
                    height: 60
                    color: theme.surface
                    radius: theme.radiusMedium
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 15
                        
                        // Icon
                        Text {
                            text: "󰕾"
                            color: theme.primary
                            font.pixelSize: 24
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 50
                            spacing: 5
                            
                            Text {
                                text: "Speakers (Built-in Audio)"
                                color: theme.text
                                font.bold: true
                            }
                            
                            // Mock Slider
                            Rectangle {
                                width: parent.width
                                height: 6
                                color: theme.surfaceVariant
                                radius: 3
                                
                                Rectangle {
                                    width: parent.width * 0.45
                                    height: parent.height
                                    color: theme.primary
                                    radius: 3
                                }
                            }
                        }
                    }
                }
            }
            
            // Input Section
            Column {
                width: parent.width
                spacing: theme.spacingMedium
                
                Text {
                    text: "Input"
                    color: theme.textSecondary
                    font.bold: true
                    font.pixelSize: theme.fontSizeMedium
                }
                
                // Mock Input Device
                Rectangle {
                    width: parent.width
                    height: 60
                    color: theme.surface
                    radius: theme.radiusMedium
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 15
                        
                        // Icon
                        Text {
                            text: "󰍬"
                            color: theme.accent
                            font.pixelSize: 24
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 50
                            spacing: 5
                            
                            Text {
                                text: "Microphone (Webcam)"
                                color: theme.text
                                font.bold: true
                            }
                            
                            // Mock Slider
                            Rectangle {
                                width: parent.width
                                height: 6
                                color: theme.surfaceVariant
                                radius: 3
                                
                                Rectangle {
                                    width: parent.width * 0.8
                                    height: parent.height
                                    color: theme.accent
                                    radius: 3
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
