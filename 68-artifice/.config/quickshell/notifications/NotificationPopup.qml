import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: notificationPopup

    property var notifications: Services.NotificationService.activeNotifications
    signal dismiss(int id)

    visible: notifications.count > 0

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-notification"

    anchors {
        top: true
        right: true
    }

    implicitWidth: Theme.Theme.notificationPopupWidth
    implicitHeight: Math.max(20, Math.min(notifications.count * (Theme.Theme.notificationHeight + Theme.Theme.spacingMedium) + 20, Theme.Theme.notificationPopupMaxHeight))

    property bool stackHovered: stackHoverArea.containsMouse

    color: "transparent"

    onDismiss: (id) => {
        Services.NotificationService.dismissActiveNotification(id);
    }

    MouseArea {
        id: stackHoverArea
        anchors.fill: parent
        hoverEnabled: true
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.Theme.spacingMedium
        spacing: Theme.Theme.spacingMedium

        Repeater {
            model: notificationPopup.notifications

            Item {
                id: notificationDelegate
                width: Theme.Theme.notificationWidth
                height: Theme.Theme.notificationHeight

                property real swipeOpacity: 1.0 - (Math.abs(mainRect.x) / width)

                Rectangle {
                    id: mainRect
                    width: parent.width
                    height: parent.height
                    color: Theme.Theme.background
                    radius: Theme.Theme.radiusLarge
                    border.color: Theme.Theme.border
                    border.width: Theme.Theme.borderWidth
                    clip: true
                    opacity: notificationDelegate.swipeOpacity

                    Behavior on x {
                        enabled: !dragArea.drag.active
                        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                    }

                    Rectangle {
                        id: progressBar
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.bottomMargin: Theme.Theme.spacingSmall
                        anchors.leftMargin: Theme.Theme.spacingSmall
                        height: Theme.Theme.progressBarHeight
                        radius: Theme.Theme.progressBarRadius
                        color: Theme.Theme.accent

                        NumberAnimation on width {
                            id: widthAnim
                            from: Theme.Theme.notificationWidth - (Theme.Theme.spacingSmall * 2)
                            to: 0
                            duration: 5000
                            paused: notificationPopup.stackHovered || dragArea.drag.active
                            onFinished: notificationPopup.dismiss(notifId)
                        }
                    }

                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        drag.target: mainRect
                        drag.axis: Drag.XAxis
                        drag.minimumX: 0
                        drag.maximumX: mainRect.width
                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onReleased: {
                            if (mainRect.x > mainRect.width / 3) {
                                notificationPopup.dismiss(notifId)
                            } else {
                                mainRect.x = 0
                            }
                        }

                        onDoubleClicked: notificationPopup.dismiss(notifId)
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                notificationPopup.dismiss(notifId);
                            } else {
                                Services.NotificationService.activateNotification(notifId);
                            }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: Theme.Theme.spacingMedium
                        spacing: Theme.Theme.spacingMedium

                        Rectangle {
                            width: Theme.Theme.iconSize
                            height: Theme.Theme.iconSize
                            color: Theme.Theme.surfaceVariant
                            radius: Theme.Theme.radiusSmall

                            Text {
                                anchors.centerIn: parent
                                text: appName ? appName.charAt(0).toUpperCase() : "N"
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.iconFontSize
                                font.bold: true
                            }
                        }

                        Column {
                            width: parent.width - 68
                            spacing: Theme.Theme.spacingSmall

                            Text {
                                text: summary || "Notification"
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeMedium
                                font.bold: true
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                text: body || ""
                                color: Theme.Theme.textSecondary
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                wrapMode: Text.WordWrap
                                width: parent.width
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 8
                        width: 20
                        height: 20
                        radius: Theme.Theme.radiusXLarge
                        color: closeMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent"
                        visible: notificationPopup.stackHovered

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeSmall
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: notificationPopup.dismiss(notifId)
                        }
                    }
                }
            }
        }
    }
}
