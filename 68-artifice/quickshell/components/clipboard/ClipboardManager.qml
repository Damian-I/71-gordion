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
                        width: parent.width - (80 + 80 + theme.spacingSmall * 2)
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
                    ClipboardTabButton { 
                        label: "Recent"
                        isActive: clipboardManager.activeTab === "Recent"
                        onClicked: clipboardManager.activeTab = "Recent"
                    }
                    ClipboardTabButton { 
                        label: "Pinned"
                        isActive: clipboardManager.activeTab === "Pinned"
                        onClicked: clipboardManager.activeTab = "Pinned"
                    }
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
                
                delegate: ClipboardItemDelegate {
                    width: ListView.view.width
                    delegateModels: modelData // Pass the raw data object
                    
                    onCopyClicked: {
                        clipboardManager.copyItem(modelData.id);
                        clipboardManager.visible = false;
                    }
                    onDeleteClicked: clipboardManager.deleteItem(modelData.id)
                    onPinClicked: clipboardManager.pinItem(modelData.id)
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
