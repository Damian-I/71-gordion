import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: notificationCenter
    

    
    visible: false
    
    signal toggleRead(int id)
    signal clearAll()
    signal copyNotifications(string text)
    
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
    property string activeFilter: "All" // "All", "Unread"
    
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
        
        Item {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            
            // Header: Title + Search + Filters
            Column {
                id: header
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: theme.spacingSmall
                
                Text {
                    text: "Notifications"
                    color: theme.text
                    font.pixelSize: theme.fontSizeLarge
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
                
                // Search Bar
                Rectangle {
                    width: parent.width
                    height: 30
                    color: theme.surface
                    radius: theme.radiusMedium
                    
                    TextInput {
                        id: searchInput
                        anchors.fill: parent
                        anchors.margins: 5
                        color: theme.text
                        font.pixelSize: theme.fontSizeNormal
                        verticalAlignment: TextInput.AlignVCenter
                        
                        property string placeholder: "Search..."
                        
                        Text {
                            text: parent.placeholder
                            color: theme.textMuted
                            visible: !parent.text && !parent.activeFocus
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                
                // Filter Buttons
                Row {
                    spacing: 5
                    
                    component FilterButton: Rectangle {
                        property string label
                        signal clicked()
                        
                        property bool isActive: notificationCenter.activeFilter === label
                        
                        width: labelText.contentWidth + 20
                        height: 24
                        color: isActive ? theme.primary : theme.surface
                        radius: theme.radiusSmall
                        
                        Text {
                            id: labelText
                            anchors.centerIn: parent
                            text: parent.label
                            color: parent.isActive ? theme.primaryText : theme.text
                            font.pixelSize: theme.fontSizeSmall
                            font.bold: parent.isActive
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: parent.clicked()
                        }
                    }
                    
                    FilterButton { label: "All"; onClicked: notificationCenter.activeFilter = "All" }
                    FilterButton { label: "Unread"; onClicked: notificationCenter.activeFilter = "Unread" }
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
                spacing: theme.spacingMedium
                focus: true
                
                model: {
                    var all = notificationCenter.notifications;
                    var filtered = all;
                    
                    if (notificationCenter.activeFilter === "Unread") {
                        filtered = filtered.filter(n => !n.read);
                    }
                    
                    if (searchInput.text !== "") {
                        var query = searchInput.text.toLowerCase();
                        filtered = filtered.filter(n => 
                            (n.summary && n.summary.toLowerCase().includes(query)) ||
                            (n.body && n.body.toLowerCase().includes(query)) ||
                            (n.appName && n.appName.toLowerCase().includes(query))
                        );
                    }
                    
                    return filtered;
                }
                
                Keys.onReturnPressed: {
                    if (currentItem) {
                        var item = notificationList.model[currentIndex];
                        if (item) {
                             notificationCenter.toggleRead(item.id);
                        }
                    }
                }
                
                delegate: Rectangle {
                    width: ListView.view.width
                    height: theme.notificationHeight
                    color: ListView.isCurrentItem ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusMedium
                    opacity: modelData.read ? 0.7 : 1.0
                    
                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                notificationCenter.toggleRead(modelData.id);
                            }
                        }
                    }
                    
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
                            
                            Rectangle {
                                visible: !modelData.read
                                width: 10
                                height: 10
                                radius: 5
                                color: theme.accent
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: -2
                                z: 1
                            }
                            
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
                    
                    // Hover Copy Button
                    Rectangle {
                        id: copyButton
                        visible: delegateMouseArea.containsMouse
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 4
                        width: 28
                        height: 28
                        color: theme.surfaceVariant
                        radius: theme.radiusSmall
                        border.color: theme.border
                        z: 10

                        Text {
                            anchors.centerIn: parent
                            text: ""
                            font.pixelSize: 14
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                var text = modelData.body || modelData.summary || "";
                                notificationCenter.copyNotifications(text);
                            }
                        }
                    }
                }
                
                Text {
                    visible: notificationList.count === 0
                    anchors.centerIn: parent
                    text: "No notifications found"
                    color: theme.textMuted
                    font.pixelSize: theme.fontSizeMedium
                }
            }
            
            // Footer Actions
            Row {
                id: footer
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: theme.spacingMedium
                
                Rectangle {
                    width: centerRect.width - theme.spacingLarge * 2
                    height: 30
                    color: theme.surface
                    radius: theme.radiusSmall
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        color: theme.text
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            notificationCenter.clearAll()
                        }
                    }
                }
            }
        }
    }
}
