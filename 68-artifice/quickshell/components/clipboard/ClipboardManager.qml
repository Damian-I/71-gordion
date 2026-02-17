import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../" as Root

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
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-clipboard"
    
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
        anchors.rightMargin: theme.spacingSmall
        y: theme.spacingSmall
        
        width: theme.popupWidth // Wider interface
        height: theme.popupHeight // Taller interface
        
        color: theme.popupBackground // Slight transparency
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
                    font.pixelSize: theme.fontSizeHeader // Larger title
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
                
                Row {
                    width: parent.width
                    spacing: theme.spacingSmall
                    
                    // Search Box
                    Rectangle {
                        width: parent.width - (pinnedTab.width + recentTab.width + theme.spacingSmall * 2)
                        height: theme.inputHeight
                        color: theme.surface
                        radius: theme.inputRadius
                        border.color: theme.border
                        border.width: theme.borderWidth
                        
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
                    
                    // Tabs
                    component TabButton: Rectangle {
                        property string label
                        property bool isActive: clipboardManager.activeTab === label
                        
                        width: 80
                        height: theme.inputHeight
                        color: isActive ? theme.primary : theme.surface
                        radius: theme.inputRadius
                        
                        Text {
                            anchors.centerIn: parent
                            text: parent.label
                            color: parent.isActive ? theme.primaryText : theme.text
                            font.bold: true
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: clipboardManager.activeTab = parent.label
                        }
                    }
                    
                    TabButton { id: recentTab; label: "Recent" }
                    TabButton { id: pinnedTab; label: "Pinned" }
                }
            }
            
            // List
            ListView {
                id: clipboardList
                anchors.top: header.bottom
                anchors.bottom: footer.top
                anchors.topMargin: theme.spacingLarge
                anchors.bottomMargin: theme.spacingLarge
                anchors.left: parent.left
                anchors.right: parent.right
                clip: true
                spacing: theme.spacingMedium
                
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
                    height: modelData.type === "image" ? 160 : Math.min(contentCol.height + theme.spacingMedium * 2, 120)
                    color: delegateMouseArea.containsMouse ? theme.surfaceVariant : theme.surface
                    radius: theme.radiusMedium
                    border.color: theme.border
                    border.width: theme.borderWidth
                    
                    Behavior on color { ColorAnimation { duration: 100 } }
                    
                    HoverHandler {
                        id: itemHover
                    }
                    
                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            clipboardManager.copyItem(modelData.id);
                            clipboardManager.visible = false;
                        }
                    }
                    
                    // Main Content
                    Row {
                        anchors.fill: parent
                        anchors.margins: theme.spacingMedium
                        spacing: theme.spacingMedium
                        
                        // Image Preview or Icon
                        Item {
                            width: modelData.type === "image" ? 140 : 40
                            height: parent.height
                            anchors.verticalCenter: parent.verticalCenter
                            
                            Image {
                                visible: modelData.type === "image"
                                anchors.fill: parent
                                source: modelData.type === "image" ? "file://" + modelData.imagePath : ""
                                fillMode: Image.PreserveAspectFit
                                cache: false
                                smooth: true
                                mipmap: true
                            }
                            
                            Text {
                                visible: modelData.type !== "image"
                                anchors.centerIn: parent
                                text: "󰅍" // text icon
                                font.pixelSize: 24
                                color: theme.primary
                            }
                        }
                        
                        // Text Content
                        Column {
                            id: contentCol
                            width: parent.width - (modelData.type === "image" ? 140 : 40) - theme.spacingMedium - 80 // reserved for actions
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4
                            
                            Text {
                                text: {
                                    if (modelData.type === "image") return "Image Capture";
                                    return (modelData.text && modelData.text.trim() !== "") ? modelData.text : "(empty)";
                                }
                                color: theme.text
                                font.pixelSize: theme.fontSizeNormal
                                elide: Text.ElideRight
                                width: parent.width
                                maximumLineCount: 4
                                wrapMode: Text.WordWrap
                                lineHeight: 1.2
                            }
                            
                            Text {
                                text: {
                                    if (!modelData.timestamp) return "";
                                    var date = new Date(modelData.timestamp);
                                    // Use relative time if recent, else full date
                                    var now = new Date();
                                    var diff = (now - date) / 1000;
                                    if (diff < 60) return "Just now";
                                    if (diff < 3600) return Math.floor(diff / 60) + "m ago";
                                    if (diff < 86400) return Math.floor(diff / 3600) + "h ago";
                                    return date.toLocaleDateString() + " " + date.toLocaleTimeString();
                                }
                                color: theme.textMuted
                                font.pixelSize: theme.fontSizeSmall
                            }
                        }
                    }
                    
                    // Floating Actions (Top Right)
                    Row {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        spacing: 8
                        
                        // Pin Button
                        Rectangle {
                            width: theme.iconButtonSize
                            height: theme.iconButtonSize
                            radius: theme.iconButtonRadius
                            color: pinMouseArea.containsMouse ? (theme ? theme.surface : "white") : "transparent"
                            // Use safe boolean coercion
                            property bool isPinned: modelData && modelData.pinned === true
                            visible: itemHover.hovered || isPinned
                            
                            // Safe color resolution
                            property color pinIconColor: {
                                if (parent.isPinned) {
                                    return (theme && theme.primary) ? theme.primary : "blue"
                                }
                                return (theme && theme.textMuted) ? theme.textMuted : "gray"
                            }

                            Text {
                                anchors.centerIn: parent
                                text: parent.isPinned ? "󰐃" : "󰐄"
                                font.pixelSize: 16
                                color: parent.pinIconColor
                            }
                            
                            MouseArea {
                                id: pinMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: clipboardManager.pinItem(modelData.id)
                            }
                        }
                        
                        // Delete Button
                        Rectangle {
                            width: theme.iconButtonSize
                            height: theme.iconButtonSize
                            radius: theme.iconButtonRadius
                            color: deleteMouseArea.containsMouse ? (theme ? theme.error : "red") : "transparent"
                            // Check pinned status safely
                            visible: itemHover.hovered && !(modelData && modelData.pinned === true)
                            
                            // Safe color resolution
                            property color deleteIconColor: {
                                if (deleteMouseArea.containsMouse) {
                                    return (theme && theme.onError) ? theme.onError : "white"
                                }
                                return (theme && theme.textMuted) ? theme.textMuted : "gray"
                            }
                            
                            Text {
                                anchors.centerIn: parent
                                text: "󰅖"
                                font.pixelSize: 16
                                color: parent.deleteIconColor
                            }
                            
                            MouseArea {
                                id: deleteMouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: clipboardManager.deleteItem(modelData.id)
                            }
                        }
                    }
                }
                
                Text {
                    visible: clipboardList.count === 0
                    anchors.centerIn: parent
                    text: searchInput.text !== "" ? "No matches found" : "Clipboard empty"
                    color: theme.textMuted
                    font.pixelSize: theme.fontSizeLarge
                }
            }
            
            // Footer
            Row {
                id: footer
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                spacing: theme.spacingMedium
                
                Rectangle {
                    width: 120
                    height: theme.buttonHeight
                    color: clearMouseArea.containsMouse ? theme.error : "transparent"
                    radius: theme.radiusMedium
                    border.color: theme.error
                    border.width: theme.borderWidth
                    visible: clipboardManager.activeTab === "Recent" && clipboardManager.clipboardItems.length > 0
                    
                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        color: clearMouseArea.containsMouse ? theme.onError : theme.error
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: clearMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: clipboardManager.clearAll()
                    }
                }
            }
        }
    }
}
