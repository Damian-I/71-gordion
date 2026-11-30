import QtQuick
import Quickshell
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: root

    required property var modelData

    signal readClicked(var id)
    signal copyClicked(string text)
    signal deleteClicked(var id)

    width: ListView.view.width
    height: contentCol.height + Theme.Theme.spacingLarge + Theme.Theme.spacingSmall + 4
    color: itemHover.hovered ? Theme.Theme.surfaceVariant : Theme.Theme.surface
    radius: Theme.Theme.radiusXLarge
    opacity: (modelData && modelData.read) ? 0.6 : 1.0

    Behavior on color { ColorAnimation { duration: 100 } }

    HoverHandler { id: itemHover }

    MouseArea {
        id: delegateMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                root.deleteClicked(modelData.id);
            } else if (mouse.button === Qt.MiddleButton) {
                root.readClicked(modelData.id);
            } else {
                Services.NotificationService.activateHistoryNotification(modelData.id, modelData.appName);
            }
        }
    }

    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.Theme.spacingMedium + 2
        spacing: Theme.Theme.spacingMedium + 2

        Rectangle {
            width: Theme.Theme.iconSize
            height: Theme.Theme.iconSize
            color: Theme.Theme.surfaceVariant
            radius: Theme.Theme.radiusXLarge
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                visible: modelData && !modelData.read
                width: Theme.Theme.unreadDotSize
                height: Theme.Theme.unreadDotSize
                radius: Theme.Theme.unreadDotSize / 2
                color: Theme.Theme.accent
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.Theme.unreadDotMargin
                z: 1
                border.width: Theme.Theme.spacingTiny
                border.color: Theme.Theme.surface
            }

            Text {
                anchors.centerIn: parent
                text: (modelData && modelData.appName) ? modelData.appName.charAt(0).toUpperCase() : "N"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.iconFontSize
                font.bold: true
            }
        }

        Column {
            id: contentCol
            width: parent.width - Theme.Theme.iconSize - Theme.Theme.spacingLarge * 2 + 8
            spacing: Theme.Theme.spacingSmall - 1
            anchors.verticalCenter: parent.verticalCenter

            Row {
                spacing: Theme.Theme.spacingSmall + 3
                Text {
                    text: (modelData && modelData.appName) ? modelData.appName : "System"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeCaption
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
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeCaption
                }
            }

            Text {
                text: (modelData && modelData.summary) ? modelData.summary : "Notification"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeSubtitle
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }

            Text {
                text: (modelData && modelData.body) ? modelData.body : ""
                color: Theme.Theme.textSecondary
                font.pixelSize: Theme.Theme.fontSizeBody
                wrapMode: Text.WordWrap
                width: parent.width
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.Theme.spacingSmall + 3
        spacing: Theme.Theme.spacingSmall + 3
        visible: itemHover.hovered

        Rectangle {
            width: Theme.Theme.iconButtonSize
            height: Theme.Theme.iconButtonSize
            radius: Theme.Theme.iconButtonRadius
            color: readMouseArea.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

            Text {
                anchors.centerIn: parent
                text: (modelData && modelData.read) ? "" : ""
                font.pixelSize: Theme.Theme.fontSizeLarge
                color: readMouseArea.containsMouse ? Theme.Theme.text : Theme.Theme.textMuted
            }

            MouseArea {
                id: readMouseArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.readClicked(modelData.id)
            }
        }

        Rectangle {
            width: Theme.Theme.iconButtonSize
            height: Theme.Theme.iconButtonSize
            radius: Theme.Theme.iconButtonRadius
            color: copyMouseArea.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

            Text {
                anchors.centerIn: parent
                text: ""
                font.pixelSize: Theme.Theme.fontSizeLarge
                color: copyMouseArea.containsMouse ? Theme.Theme.text : Theme.Theme.textMuted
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

        Rectangle {
            width: Theme.Theme.iconButtonSize
            height: Theme.Theme.iconButtonSize
            radius: Theme.Theme.iconButtonRadius
            color: deleteMouseArea.containsMouse ? Theme.Theme.error : "transparent"

            Text {
                anchors.centerIn: parent
                text: "󰅖"
                font.pixelSize: Theme.Theme.fontSizeLarge
                color: deleteMouseArea.containsMouse ? Theme.Theme.text : Theme.Theme.textMuted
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
