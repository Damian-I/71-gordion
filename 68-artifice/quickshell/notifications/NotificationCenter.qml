import QtQuick
import QtQuick.Layouts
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
                font.pixelSize: Theme.Theme.fontSizeDate
            }
        }

        Rectangle {
            id: footer
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 48
            color: "transparent"

            property int selectedIndex: 0
            property var options: [
                { label: "older than 1 hour",  minutes: 60 },
                { label: "older than 6 hours", minutes: 360 },
                { label: "older than a day",   minutes: 1440 }
            ]
            property bool dropdownOpen: false

            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 8
                height: parent.height - 8
                spacing: Theme.Theme.spacingSmall

                // ──── Split button: action | dropdown arrow ────
                Rectangle {
                    id: dropdownBtn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Theme.Theme.surface
                    radius: Theme.Theme.radiusMedium
                    border.color: Theme.Theme.border
                    border.width: Theme.Theme.borderWidth

                    Row {
                        anchors.fill: parent

                        // Main action area
                        Rectangle {
                            id: actionArea
                            width: parent.width - arrowArea.width
                            height: parent.height
                            color: actionMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent"
                            radius: Theme.Theme.radiusMedium

                            Text {
                                anchors.centerIn: parent
                                text: "Clear " + footer.options[footer.selectedIndex].label
                                font.bold: true
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                color: Theme.Theme.text
                            }

                            MouseArea {
                                id: actionMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    footer.dropdownOpen = false;
                                    Services.NotificationService.clearOlderThan(footer.options[footer.selectedIndex].minutes);
                                }
                            }
                        }

                        // Divider
                        Rectangle {
                            width: 1
                            height: parent.height * 0.6
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.Theme.border
                        }

                        // Arrow area
                        Rectangle {
                            id: arrowArea
                            width: 36
                            height: parent.height
                            color: arrowMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent"
                            radius: Theme.Theme.radiusMedium

                            Text {
                                anchors.centerIn: parent
                                text: footer.dropdownOpen ? "▲" : "▼"
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                color: Theme.Theme.textMuted
                            }

                            MouseArea {
                                id: arrowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: footer.dropdownOpen = !footer.dropdownOpen
                            }
                        }
                    }
                }

                // ──── Read All button ────
                Rectangle {
                    id: readAllBtn
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                    color: readAllMouse.containsMouse ? Theme.Theme.primary : Theme.Theme.surface
                    radius: Theme.Theme.radiusMedium
                    border.color: Theme.Theme.border
                    border.width: Theme.Theme.borderWidth

                    Text {
                        anchors.centerIn: parent
                        text: "Read All"
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        color: readAllMouse.containsMouse ? Theme.Theme.primaryText : Theme.Theme.text
                    }

                    MouseArea {
                        id: readAllMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NotificationService.markAllRead()
                    }
                }

                // ──── Clear All button ────
                Rectangle {
                    id: clearAllBtn
                    Layout.preferredWidth: 90
                    Layout.fillHeight: true
                    color: clearAllMouse.containsMouse ? Theme.Theme.error : Theme.Theme.surface
                    radius: Theme.Theme.radiusMedium
                    border.color: Theme.Theme.border
                    border.width: Theme.Theme.borderWidth

                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        font.bold: true
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        color: clearAllMouse.containsMouse ? Theme.Theme.onError : Theme.Theme.error
                    }

                    MouseArea {
                        id: clearAllMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NotificationService.clearAll()
                    }
                }
            }
        }

        // ──── Dropdown menu (opens upward) ────
        Rectangle {
            id: dropdownMenuContainer
            visible: footer.dropdownOpen
            anchors.bottom: footer.top
            anchors.bottomMargin: Theme.Theme.spacingSmall
            anchors.left: footer.left
            width: dropdownBtn.width
            height: dropdownCol.height
            color: Theme.Theme.surface
            radius: Theme.Theme.radiusMedium
            border.color: Theme.Theme.border
            border.width: Theme.Theme.borderWidth
            z: 200
            clip: true

            Column {
                id: dropdownCol
                width: parent.width
                spacing: 0

                Repeater {
                    model: footer.options

                    Rectangle {
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 36
                        color: optMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent"

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: index < footer.options.length - 1 ? 1 : 0
                            color: Theme.Theme.border
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "Clear " + modelData.label
                            font.pixelSize: Theme.Theme.fontSizeSmall
                            font.bold: true
                            color: index === footer.selectedIndex ? Theme.Theme.primary : Theme.Theme.text
                        }

                        MouseArea {
                            id: optMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                footer.selectedIndex = index;
                                footer.dropdownOpen = false;
                            }
                        }
                    }
                }
            }
        }
    }
}
}
