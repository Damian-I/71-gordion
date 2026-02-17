import QtQuick
import Quickshell
import "../../" as Root
import Quickshell.Services.SystemTray

Rectangle {
    Root.Theme { id: theme }
    
    id: statusTray
    
    // Width depends on content
    width: contentRow.width
    height: theme.barItemHeight
    color: "transparent" // container is transparent
    
    property bool expanded: false
    signal clicked()
    
    Row {
        id: contentRow
        spacing: theme.spacingSmall
        
        // System Tray Items
        Row {
            visible: statusTray.expanded
            spacing: theme.spacingSmall
            
            Repeater {
                model: SystemTray.items
                
                delegate: Rectangle {
                    width: theme.systemTrayItemSize
                    height: theme.barItemHeight
                    radius: theme.radiusSmall
                    color: itemMouseArea.containsMouse ? theme.hover : "transparent"
                    
                    Image {
                        anchors.centerIn: parent
                        width: theme.iconFontSize
                        height: theme.iconFontSize
                        source: modelData.icon
                    }
                    
                    MouseArea {
                        id: itemMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                if (modelData.menu) {
                                    menuAnchor.open()
                                }
                            } else {
                                modelData.activate()
                            }
                        }
                    }
                    
                    QsMenuAnchor {
                        id: menuAnchor
                        menu: modelData.menu
                        
                        Component.onCompleted: {
                            anchor.item = parent
                        }
                    }
                }
            }
        }
        
        // Toggle Button
        Rectangle {
            width: theme.barItemWidth
            height: theme.barItemHeight
            color: toggleMouseArea.containsMouse ? theme.hover : "transparent"
            radius: theme.radiusSmall
            
            Text {
                anchors.centerIn: parent
                text: statusTray.expanded ? "󰅁" : "󰅀"
                color: theme.text
                font.pixelSize: theme.fontSizeLarge
            }
            
            MouseArea {
                id: toggleMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton
                onClicked: {
                    statusTray.expanded = !statusTray.expanded
                    statusTray.clicked()
                }
            }
        }
    }
}
