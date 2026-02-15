import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: clipboardManager
    
    visible: false
    
    property var clipboardItems: []
    property string activeTab: "Recent" // "Recent" or "Pinned"
    
    signal copyItem(string text)
    signal deleteItem(string id)
    signal pinItem(string id)
    signal clearAll()
    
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
        
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                clipboardManager.visible = false;
            }
        }
        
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
                    text: "Clipboard History"
                    color: theme.text
                    font.pixelSize: theme.fontSizeLarge
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
                
                Rectangle {
                    width: parent.width
                    height: theme.buttonHeight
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
                
                // Tabs
                Row {
                    spacing: 5
                    
                    component TabButton: Rectangle {
                        property string label
                        property bool isActive: clipboardManager.activeTab === label
                        
                        width: (header.width - 5) / 2
                        height: theme.filterButtonHeight
                        color: isActive ? theme.primary : theme.surface
                        radius: theme.radiusSmall
                        
                        Text {
                            anchors.centerIn: parent
                            text: parent.label
                            color: parent.isActive ? theme.primaryText : theme.text
                            font.pixelSize: theme.fontSizeSmall
                            font.bold: parent.isActive
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            onClicked: clipboardManager.activeTab = parent.label
                        }
                    }
                    
                    TabButton { label: "Recent" }
                    TabButton { label: "Pinned" }
                }
            }
            
            // List
            ListView {
                id: clipboardList
                anchors.top: header.bottom
                anchors.bottom: footer.top
                anchors.topMargin: theme.spacingMedium
                anchors.bottomMargin: theme.spacingMedium
                anchors.left: parent.left
                anchors.right: parent.right
                clip: true
                spacing: theme.spacingSmall
                
                model: {
                    var all = clipboardManager.clipboardItems;
                    var filtered = all;
                    
                    if (clipboardManager.activeTab === "Pinned") {
                        filtered = filtered.filter(item => item.pinned);
                    }
                    
                    if (searchInput.text !== "") {
                        var query = searchInput.text.toLowerCase();
                        filtered = filtered.filter(item => 
                            item.text && item.text.toLowerCase().includes(query)
                        );
                    }
                    
                    return filtered;
                }
                
                delegate: Rectangle {
                    width: ListView.view.width
                    height: modelData.type === "image" ? 120 : 60
                    color: delegateMouseArea.containsMouse ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusMedium
                    
                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            clipboardManager.copyItem(modelData.id);
                        }
                    }
                    
                    Row {
                        anchors.fill: parent
                        anchors.margins: theme.spacingMedium
                        spacing: theme.spacingMedium
                        
                        // Image thumbnail or text content
                        Item {
                            width: modelData.type === "image" ? 90 : parent.width - 80
                            height: parent.height
                            
                            // Image thumbnail
                            Image {
                                visible: modelData.type === "image"
                                anchors.fill: parent
                                source: modelData.type === "image" ? "file://" + modelData.imagePath : ""
                                fillMode: Image.PreserveAspectFit
                                cache: false
                                smooth: true
                            }
                            
                            // Text content
                            Column {
                                visible: modelData.type === "text" || !modelData.type
                                anchors.fill: parent
                                spacing: theme.spacingSmall
                                
                                Text {
                                    text: (modelData.text && modelData.text.trim() !== "") ? modelData.text : "(empty)"
                                    color: (modelData.text && modelData.text.trim() !== "") ? theme.text : theme.textMuted
                                    font.pixelSize: theme.fontSizeNormal
                                    elide: Text.ElideRight
                                    width: parent.width
                                    maximumLineCount: 2
                                    wrapMode: Text.WordWrap
                                }
                                
                                Text {
                                    text: {
                                        if (!modelData.timestamp) return "";
                                        var date = new Date(modelData.timestamp);
                                        return date.toLocaleString();
                                    }
                                    color: theme.textMuted
                                    font.pixelSize: theme.fontSizeSmall
                                }
                            }
                        }
                        
                        // Timestamp for images (shown next to thumbnail)
                        Text {
                            visible: modelData.type === "image"
                            anchors.verticalCenter: parent.verticalCenter
                            width: 100
                            text: {
                                var date = new Date(modelData.timestamp);
                                return "Image\n" + date.toLocaleString();
                            }
                            color: theme.text
                            font.pixelSize: theme.fontSizeSmall
                        }
                        
                        // Actions Row
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: theme.spacingSmall
                            visible: delegateMouseArea.containsMouse || modelData.pinned
                            
                            // Pin button
                            Item {
                                width: 30
                                height: 30
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.pinned ? "󰐃" : "󰐄" // pinned/unpinned icons
                                    font.pixelSize: 20
                                    color: pinMouseArea.containsMouse ? theme.primary : (modelData.pinned ? theme.primary : theme.textMuted)
                                }
                                
                                MouseArea {
                                    id: pinMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        clipboardManager.pinItem(modelData.id);
                                    }
                                }
                            }
                            
                            // Delete button
                            Item {
                                width: 30
                                height: 30
                                visible: !modelData.pinned
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "󰅖" // close/delete icon
                                    font.pixelSize: 20
                                    color: deleteMouseArea.containsMouse ? theme.error : theme.textMuted
                                }
                                
                                MouseArea {
                                    id: deleteMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onReleased: {
                                        console.log("Delete item:", modelData.id);
                                        clipboardManager.deleteItem(modelData.id);
                                    }
                                }
                            }
                        }
                    }
                }
                
                Text {
                    visible: clipboardList.count === 0
                    anchors.centerIn: parent
                    text: searchInput.text !== "" ? "No matches found" : "No clipboard history"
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
                    height: theme.buttonHeight
                    color: theme.surface
                    radius: theme.radiusSmall
                    visible: clipboardManager.activeTab === "Recent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        color: theme.text
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            clipboardManager.clearAll()
                        }
                    }
                }
            }
        }
    }
}
