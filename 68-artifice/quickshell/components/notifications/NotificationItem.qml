import QtQuick
import Quickshell
import "../../" as Root

Rectangle {
    id: root
    
    Root.Theme { id: theme }
    
    // Data model
    required property var modelData
    
    // Actions
    signal readClicked(var id)
    signal copyClicked(string text)
    signal deleteClicked(var id)
    
    width: ListView.view.width
    height: contentCol.height + 24 // Dynamic height
    color: itemHover.hovered ? theme.surfaceVariant : theme.surface
    radius: theme.radiusXLarge
    opacity: (modelData && modelData.read) ? 0.6 : 1.0
    
    Behavior on color { ColorAnimation { duration: 100 } }
    
    HoverHandler {
        id: itemHover
    }
    
    MouseArea {
        id: delegateMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
           // Toggle read on click
           root.readClicked(modelData.id);
        }
    }
    
    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        spacing: 12
        
        // Icon Area
        Rectangle {
            width: theme.iconSize
            height: theme.iconSize
            color: theme.surfaceVariant
            radius: theme.radiusXLarge
            anchors.verticalCenter: parent.verticalCenter
            
            // Unread Dot
            Rectangle {
                visible: modelData && !modelData.read
                width: 10
                height: 10
                radius: 5
                color: theme.accent
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: -2
                z: 1
                border.width: 2
                border.color: theme.surface
            }
            
            Text {
                anchors.centerIn: parent
                text: (modelData && modelData.appName) ? modelData.appName.charAt(0).toUpperCase() : "N"
                color: theme.text
                font.pixelSize: theme.iconFontSize
                font.bold: true
            }
        }
        
        // Text Content
        Column {
            id: contentCol
            width: parent.width - 60 - 40 // icon + spacing + actions
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter
            
            Row {
                spacing: 8
                Text {
                    text: (modelData && modelData.appName) ? modelData.appName : "System"
                    color: theme.textMuted
                    font.pixelSize: 11
                    font.capitalization: Font.AllUppercase
                }
                Text {
                    text: {
                         if (!modelData || !modelData.timestamp) return "";
                         var date = new Date(modelData.timestamp);
                         var now = new Date();
                         var diff = (now - date) / 1000;
                         if (diff < 60) return "Just now";
                         if (diff < 3600) return Math.floor(diff / 60) + "m ago";
                         return date.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
                    }
                    color: theme.textMuted
                    font.pixelSize: 11
                }
            }
            
            Text {
                text: (modelData && modelData.summary) ? modelData.summary : "Notification"
                color: theme.text
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            
            Text {
                text: (modelData && modelData.body) ? modelData.body : ""
                color: theme.textSecondary
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                width: parent.width
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }
    
    // Action Buttons (Appear on Hover)
    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        spacing: 8
        visible: itemHover.hovered
        
        // Mark Read/Unread Button
        Rectangle {
            width: theme.iconButtonSize
            height: theme.iconButtonSize
            radius: theme.iconButtonRadius
            color: readMouseArea.containsMouse ? theme.surfaceVariant : "transparent"
            
            Text {
                anchors.centerIn: parent
                text: (modelData && modelData.read) ? "" : ""
                font.pixelSize: 16
                color: readMouseArea.containsMouse ? theme.text : theme.textMuted
            }
            
            MouseArea {
                id: readMouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.readClicked(modelData.id)
            }
        }

        // Copy Button
        Rectangle {
            width: theme.iconButtonSize
            height: theme.iconButtonSize
            radius: theme.iconButtonRadius
            color: copyMouseArea.containsMouse ? theme.surfaceVariant : "transparent"
            
            Text {
                anchors.centerIn: parent
                text: ""
                font.pixelSize: 16
                color: copyMouseArea.containsMouse ? theme.text : theme.textMuted
            }
            
            MouseArea {
                id: copyMouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    var txt = (modelData.summary || "") + "\n" + (modelData.body || "");
                    root.copyClicked(txt);
                }
            }
        }
        
        // Delete Button
        Rectangle {
            width: theme.iconButtonSize
            height: theme.iconButtonSize
            radius: theme.iconButtonRadius
            color: deleteMouseArea.containsMouse ? theme.error : "transparent"
            
            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.pixelSize: 16
                color: deleteMouseArea.containsMouse ? theme.onError : theme.textMuted
            }
            
            MouseArea {
                id: deleteMouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.deleteClicked(modelData.id) 
            }
        }
    }
}
