import QtQuick
import Quickshell
import "../../" as Root

Rectangle {
    Root.Theme { id: theme }

    id: delegate
    width: parent ? parent.width : 300
    height: {
        if (delegateModels.type === "image") return 160;
        return Math.min(contentCol.height + theme.spacingMedium * 2, 120);
    }
    color: delegateMouseArea.containsMouse ? theme.surfaceVariant : theme.surface
    radius: theme.radiusMedium
    border.color: theme.border
    border.width: theme.borderWidth

    property var delegateModels: ({}) // Should receive model/modelData

    signal copyClicked()
    signal deleteClicked()
    signal pinClicked()

    Behavior on color { ColorAnimation { duration: 100 } }

    HoverHandler {
        id: itemHover
    }

    MouseArea {
        id: delegateMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: delegate.copyClicked()
    }

    // Main Content
    Row {
        anchors.fill: parent
        anchors.margins: theme.spacingMedium
        spacing: theme.spacingMedium

        // Image Preview or Icon
        Item {
            width: delegateModels.type === "image" ? 140 : 40
            height: parent.height
            anchors.verticalCenter: parent.verticalCenter

            Image {
                visible: delegateModels.type === "image"
                anchors.fill: parent
                source: delegateModels.type === "image" ? "file://" + delegateModels.imagePath : ""
                fillMode: Image.PreserveAspectFit
                cache: false
                smooth: true
                mipmap: true
            }

            Text {
                visible: delegateModels.type !== "image"
                anchors.centerIn: parent
                text: "󰅍" // text icon
                font.pixelSize: 24
                color: theme.primary
            }
        }

        // Text Content
        Column {
            id: contentCol
            width: parent.width - (delegateModels.type === "image" ? 140 : 40) - theme.spacingMedium - 80 // reserved for actions
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                text: {
                    if (delegateModels.type === "image") return "Image Capture";
                    return (delegateModels.text && delegateModels.text.trim() !== "") ? delegateModels.text : "(empty)";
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
                    if (!delegateModels.timestamp) return "";
                    var date = new Date(delegateModels.timestamp);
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
            property bool isPinned: delegateModels && delegateModels.pinned === true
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
                onClicked: delegate.pinClicked()
            }
        }

        // Delete Button
        Rectangle {
            width: theme.iconButtonSize
            height: theme.iconButtonSize
            radius: theme.iconButtonRadius
            color: deleteMouseArea.containsMouse ? (theme ? theme.error : "red") : "transparent"
            // Check pinned status safely
            visible: itemHover.hovered && !(delegateModels && delegateModels.pinned === true)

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
                onClicked: delegate.deleteClicked()
            }
        }
    }
}
