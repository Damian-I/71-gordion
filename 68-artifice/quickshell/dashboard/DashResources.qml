import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

RowLayout {
    id: root
    spacing: Theme.Theme.spacingMedium
    Layout.fillWidth: true

    // CPU Monitor Card
    Rectangle {
        Layout.fillWidth: true
        height: Theme.Theme.overviewCardHeight + 16
        radius: Theme.Theme.radiusLarge
        color: Theme.Theme.surface
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        RowLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            Rectangle {
                width: 36
                height: 36
                radius: 18
                color: Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.15)

                Text {
                    anchors.centerIn: parent
                    text: "󰍛"
                    color: Theme.Theme.primary
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "CPU"
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Services.SystemService.cpuUsage.toFixed(1) + "%"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 6
                    radius: 3
                    color: Theme.Theme.surfaceVariant

                    Rectangle {
                        width: parent.width * (Services.SystemService.cpuUsage / 100)
                        height: parent.height
                        radius: parent.radius
                        color: Theme.Theme.primary

                        Behavior on width {
                            NumberAnimation { duration: 300; easing.type: Easing.OutQuad }
                        }
                    }
                }
            }
        }
    }

    // RAM Monitor Card
    Rectangle {
        Layout.fillWidth: true
        height: Theme.Theme.overviewCardHeight + 16
        radius: Theme.Theme.radiusLarge
        color: Theme.Theme.surface
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        RowLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            Rectangle {
                width: 36
                height: 36
                radius: 18
                color: Qt.rgba(Theme.Theme.textSecondary.r, Theme.Theme.textSecondary.g, Theme.Theme.textSecondary.b, 0.15)

                Text {
                    anchors.centerIn: parent
                    text: "󰘚"
                    color: Theme.Theme.textSecondary
                    font.pixelSize: Theme.Theme.fontSizeLarge
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "RAM"
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: Services.SystemService.ramText
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 6
                    radius: 3
                    color: Theme.Theme.surfaceVariant

                    Rectangle {
                        width: parent.width * (Services.SystemService.ramUsage / 100)
                        height: parent.height
                        radius: parent.radius
                        color: Theme.Theme.textSecondary

                        Behavior on width {
                            NumberAnimation { duration: 300; easing.type: Easing.OutQuad }
                        }
                    }
                }
            }
        }
    }
}
