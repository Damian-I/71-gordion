import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme as Theme

Rectangle {
    id: statusTray

    width: contentRow.width
    height: Theme.Theme.barItemHeight
    color: "transparent"

    property bool expanded: false
    signal clicked()

    Row {
        id: contentRow
        spacing: Theme.Theme.spacingSmall

        // System Tray Items
        Row {
            visible: statusTray.expanded
            spacing: Theme.Theme.spacingSmall

            Repeater {
                model: SystemTray.items

                delegate: Rectangle {
                    width: Theme.Theme.systemTrayItemSize
                    height: Theme.Theme.barItemHeight
                    radius: Theme.Theme.radiusSmall
                    color: itemMouseArea.containsMouse ? Theme.Theme.hover : "transparent"

                    Image {
                        anchors.centerIn: parent
                        width: Theme.Theme.iconFontSize
                        height: Theme.Theme.iconFontSize
                        source: modelData.icon
                    }

                    MouseArea {
                        id: itemMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                if (modelData.menu) {
                                    menuAnchor.open()
                                }
                            } else {
                                modelData.activate()
                            }
                        }
                    }

                    QsMenuAnchor {
                        id: menuAnchor
                        menu: modelData.menu

                        Component.onCompleted: {
                            anchor.item = parent
                        }
                    }
                }
            }
        }

        // Toggle Button
        Rectangle {
            width: Theme.Theme.barItemWidth
            height: Theme.Theme.barItemHeight
            color: toggleMouseArea.containsMouse ? Theme.Theme.hover : "transparent"
            radius: Theme.Theme.radiusSmall

            Text {
                anchors.centerIn: parent
                text: statusTray.expanded ? "󰅁" : "󰅀"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeLarge
            }

            MouseArea {
                id: toggleMouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton
                onClicked: {
                    statusTray.expanded = !statusTray.expanded
                    statusTray.clicked()
                }
            }
        }
    }
}
