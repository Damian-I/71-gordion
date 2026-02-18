import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: notificationCenter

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

    MouseArea {
        anchors.fill: parent
        onPressed: notificationCenter.visible = false
        z: -1
    }

    property string activeFilter: "All"

    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.panelWidth
        height: Theme.Theme.panelHeight

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                notificationCenter.visible = false;
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }

        Item {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingLarge

            // Header
            Column {
                id: header
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: Theme.Theme.spacingSmall
                z: 10

                Text {
                    text: "Notifications"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeHeader
                    font.bold: true
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }

                Row {
                    width: parent.width
                    spacing: Theme.Theme.spacingSmall

                    Rectangle {
                        height: Theme.Theme.inputHeight
                        width: parent.width - unreadFilter.width - Theme.Theme.spacingSmall
                        color: Theme.Theme.surface
                        radius: Theme.Theme.inputRadius

                        TextInput {
                            id: searchInput
                            anchors.fill: parent
                            anchors.margins: 8
                            color: Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true

                            Text {
                                text: "Search..."
                                color: Theme.Theme.textMuted
                                visible: !parent.text && !parent.activeFocus
                                anchors.verticalCenter: parent.verticalCenter
                                leftPadding: 8
                            }
                        }
                    }

                    Rectangle {
                        id: unreadFilter
                        width: 80
                        height: Theme.Theme.inputHeight
                        color: notificationCenter.activeFilter === "Unread" ? Theme.Theme.primary : Theme.Theme.surface
                        radius: Theme.Theme.inputRadius

                        Text {
                            anchors.centerIn: parent
                            text: "Unread"
                            color: notificationCenter.activeFilter === "Unread" ? Theme.Theme.primaryText : Theme.Theme.text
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

            ListView {
                id: notificationList
                anchors.top: header.bottom
                anchors.bottom: footer.top
                anchors.topMargin: Theme.Theme.spacingMedium
                anchors.bottomMargin: Theme.Theme.spacingMedium
                anchors.left: parent.left
                anchors.right: parent.right
                clip: true
                spacing: 8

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
                    var all = Services.NotificationService.allNotifications || [];
                    var filtered = [];
                    for (var i = 0; i < all.length; i++) {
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
                        if (include) filtered.push(n);
                    }
                    return filtered;
                }

                delegate: NotificationItem {
                    onReadClicked: (id) => Services.NotificationService.toggleRead(id)
                    onCopyClicked: (text) => Services.NotificationService.copyText(text)
                    onDeleteClicked: (id) => Services.NotificationService.deleteNotification(id)
                }

                Text {
                    visible: notificationList.count === 0
                    anchors.centerIn: parent
                    text: searchInput.text !== "" ? "No matches found" : "No notifications"
                    color: Theme.Theme.textMuted
                    font.pixelSize: 18
                }
            }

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
                    color: clearAllHover.hovered ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    radius: Theme.Theme.radiusXLarge

                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        font.bold: true
                        color: Theme.Theme.text
                    }

                    HoverHandler { id: clearAllHover }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NotificationService.clearAll()
                    }
                }
            }
        }
    }
}
