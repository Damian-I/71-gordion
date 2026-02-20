import QtQuick
import Quickshell
import qs.theme as Theme

Rectangle {
    id: delegate
    width: parent ? parent.width : 300
    height: {
        if (delegateModels.type === "image") return 160;
        return Math.min(contentCol.height + Theme.Theme.spacingMedium * 2, 120);
    }
    color: (delegateMouseArea.containsMouse || ListView.isCurrentItem) ? Theme.Theme.surfaceVariant : Theme.Theme.surface
    radius: Theme.Theme.radiusMedium
    border.color: ListView.isCurrentItem ? Theme.Theme.primary : Theme.Theme.border
    border.width: ListView.isCurrentItem ? 2 : Theme.Theme.borderWidth

    property var delegateModels: ({})

    readonly property bool isFile: {
        if (!delegateModels || !delegateModels.text) return false;
        const text = delegateModels.text.trim();
        return text.startsWith("file://") || text.includes("\nfile://");
    }

    readonly property bool isMagnet: {
        if (!delegateModels || !delegateModels.text) return false;
        const text = delegateModels.text.trim();
        return text.startsWith("magnet:?");
    }

    signal copyClicked()
    signal deleteClicked()
    signal pinClicked()

    Behavior on color { ColorAnimation { duration: 100 } }

    HoverHandler { id: itemHover }

    MouseArea {
        id: delegateMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: delegate.copyClicked()
    }

    Row {
        anchors.fill: parent
        anchors.margins: Theme.Theme.spacingMedium
        spacing: Theme.Theme.spacingMedium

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
                text: {
                    if (delegate.isMagnet) return "";
                    if (delegate.isFile) return "󰉋";
                    return "󰅍";
                }
                font.pixelSize: Theme.Theme.fontSizeHeader
                color: Theme.Theme.primary
            }
        }

        Column {
            id: contentCol
            width: parent.width - (delegateModels.type === "image" ? 140 : 40) - Theme.Theme.spacingMedium - 80
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                text: {
                    if (delegateModels.type === "image") return "Image Capture";
                    return (delegateModels.text && delegateModels.text.trim() !== "") ? delegateModels.text : "(empty)";
                }
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeNormal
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
                    var now = new Date();
                    var diff = (now - date) / 1000;
                    if (diff < 60) return "Just now";
                    if (diff < 3600) return Math.floor(diff / 60) + "m ago";
                    if (diff < 86400) return Math.floor(diff / 3600) + "h ago";
                    return date.toLocaleDateString() + " " + date.toLocaleTimeString();
                }
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeSmall
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        spacing: 8

        Rectangle {
            width: Theme.Theme.iconButtonSize
            height: Theme.Theme.iconButtonSize
            radius: Theme.Theme.iconButtonRadius
            color: pinMouseArea.containsMouse ? Theme.Theme.surface : "transparent"

            property bool isPinned: delegateModels && delegateModels.pinned === true
            visible: itemHover.hovered || isPinned

            Text {
                anchors.centerIn: parent
                text: parent.isPinned ? "󰐃" : "󰐄"
                font.pixelSize: Theme.Theme.fontSizeLarge
                color: parent.isPinned ? Theme.Theme.primary : Theme.Theme.textMuted
            }

            MouseArea {
                id: pinMouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: delegate.pinClicked()
            }
        }

        Rectangle {
            width: Theme.Theme.iconButtonSize
            height: Theme.Theme.iconButtonSize
            radius: Theme.Theme.iconButtonRadius
            color: deleteMouseArea.containsMouse ? Theme.Theme.error : "transparent"
            visible: itemHover.hovered && !(delegateModels && delegateModels.pinned === true)

            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.pixelSize: Theme.Theme.fontSizeLarge
                color: deleteMouseArea.containsMouse ? Theme.Theme.onError : Theme.Theme.textMuted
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
