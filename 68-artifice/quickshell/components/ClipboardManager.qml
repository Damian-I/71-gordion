import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: clipboardManager
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-clipboard-manager"
    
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
        onPressed: clipboardManager.visible = false
    }
    
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            clipboardManager.visible = false;
        }
    }
    
    Rectangle {
        id: centerRect
        // Align to top right area, next to where the clipboard icon is
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingLarge
        y: theme.spacingSmall
        
        width: theme.calendarWidth
        height: theme.calendarHeight
        
        color: theme.background
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Item {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            
            // Header
            Column {
                id: header
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: theme.spacingSmall
                
                Text {
                    text: "Clipboard Manager"
                    color: theme.text
                    font.pixelSize: theme.fontSizeLarge
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
            }
            
            // Placeholder content
            Column {
                anchors.centerIn: parent
                spacing: theme.spacingMedium
                
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "󰅇"
                    color: theme.textMuted
                    font.pixelSize: 48
                }
                
                Text {
                    text: "Clipboard history will appear here"
                    color: theme.textMuted
                    font.pixelSize: theme.fontSizeMedium
                }
            }
        }
    }
}
