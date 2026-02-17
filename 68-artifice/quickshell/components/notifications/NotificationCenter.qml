import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../" as Root

PanelWindow {
    Root.Theme { id: theme }

    id: notificationCenter
    
    
    signal toggleRead(var id)
    signal clearAll()
    signal copyNotifications(string text)
    signal deleteNotification(var id)
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-notification-center"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    
    color: "transparent"
    visible: false
    
    // Close on click outside
    MouseArea {
        anchors.fill: parent
        onPressed: notificationCenter.visible = false
        z: -1
    }
    
    property var notifications: []
    property string activeFilter: "All"
    
    Rectangle {
        id: centerRect
        // Center on screen for        // Align to top right area where bell is.
        anchors.right: parent.right
        anchors.rightMargin: theme.spacingSmall
        y: theme.spacingSmall
        
        // Increased size
        // Increased size
        width: theme.popupWidth
        height: theme.popupHeight
        
        color: theme.popupBackground
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                notificationCenter.visible = false;
            }
        }
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true 
            // no onClicked needed, just blocking propagation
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
                z: 10
                
                Text {
                    text: "Notifications"
                    color: theme.text
                    font.pixelSize: theme.fontSizeHeader
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
                
                // Search & Filter Row
                Row {
                    width: parent.width
                    spacing: theme.spacingSmall
                    
                    // Search Box
                    Rectangle {
                        height: theme.inputHeight
                        width: parent.width - unreadFilter.width - theme.spacingSmall
                        color: theme.surface
                        radius: theme.inputRadius
                        
                        TextInput {
                            id: searchInput
                            anchors.fill: parent
                            anchors.margins: 8
                            color: theme.text
                            font.pixelSize: theme.fontSizeNormal
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            
                            property string placeholder: "Search..."
                            
                            Text {
                                text: parent.placeholder
                                color: theme.textMuted
                                visible: !parent.text && !parent.activeFocus
                                anchors.verticalCenter: parent.verticalCenter
                                leftPadding: 8
                            }
                        }
                    }
                    
                    // Unread Only Toggle
                    Rectangle {
                        id: unreadFilter
                        width: 80
                        height: theme.inputHeight
                        color: notificationCenter.activeFilter === "Unread" ? theme.primary : theme.surface
                        radius: theme.inputRadius
                        
                        Text {
                            anchors.centerIn: parent
                            text: "Unread"
                            color: notificationCenter.activeFilter === "Unread" ? theme.primaryText : theme.text
                            font.bold: true
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: notificationCenter.activeFilter = (notificationCenter.activeFilter === "Unread" ? "All" : "Unread")
                        }
                    }
                }
            }
            
            // List
            ListView {
                id: notificationList
                anchors.top: header.bottom
                anchors.bottom: footer.top
                anchors.topMargin: theme.spacingMedium
                anchors.bottomMargin: theme.spacingMedium
                anchors.left: parent.left
                anchors.right: parent.right
                clip: true
                spacing: 8
                
                // Animations
                add: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
                    NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 200 }
                }
                
                remove: Transition {
                    NumberAnimation { property: "opacity"; to: 0; duration: 200 }
                    NumberAnimation { property: "scale"; to: 0.9; duration: 200 }
                }
                
                displaced: Transition {
                    NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutQuad }
                }
                
                model: {
                    var all = notificationCenter.notifications || [];
                    var filtered = [];
                    
                    // Filter logic
                    for(var i=0; i<all.length; i++) {
                        var n = all[i];
                        var include = true;
                        
                        if (notificationCenter.activeFilter === "Unread" && n.read) include = false;
                        
                        if (searchInput.text !== "") {
                            var query = searchInput.text.toLowerCase();
                            var matches = (n.summary && n.summary.toLowerCase().includes(query)) ||
                                          (n.body && n.body.toLowerCase().includes(query)) ||
                                          (n.appName && n.appName.toLowerCase().includes(query));
                            if (!matches) include = false;
                        }
                        
                        if(include) filtered.push(n);
                    }
                    
                    return filtered;
                }
                
                delegate: NotificationItem {
                    // modelData is automatically provided by ListView
                    
                    onReadClicked: (id) => notificationCenter.toggleRead(id)
                    onCopyClicked: (text) => notificationCenter.copyNotifications(text)
                    onDeleteClicked: (id) => notificationCenter.deleteNotification(id)
                }
                
                Text {
                    visible: notificationList.count === 0
                    anchors.centerIn: parent
                    text: searchInput.text !== "" ? "No matches found" : "No notifications"
                    color: theme.textMuted
                    font.pixelSize: 18
                }
            }
            
            // Footer
            Rectangle {
                id: footer
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 48
                color: "transparent"
                
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 8
                    color: clearAllHover.hovered ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusXLarge
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        font.bold: true
                        color: theme.text
                    }
                    
                    HoverHandler { id: clearAllHover }
                    
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notificationCenter.clearAll()
                    }
                }
            }
        }
    }
}
