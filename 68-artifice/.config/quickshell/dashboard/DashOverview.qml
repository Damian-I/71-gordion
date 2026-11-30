import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

Item {
    id: overviewTab
    implicitHeight: overviewColumn.implicitHeight
    implicitWidth: parent ? parent.width : Theme.Theme.dashboardWidth

    ColumnLayout {
        id: overviewColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Theme.Theme.spacingMedium

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.Theme.overviewClockSize + Theme.Theme.spacingSmall
            spacing: Theme.Theme.spacingLarge

            Text {
                id: clockText
                text: Qt.formatTime(new Date(), "HH:mm")
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.overviewClockSize
                font.bold: true
                Layout.alignment: Qt.AlignVCenter

                Timer {
                    interval: 1000
                    running: overviewTab.visible
                    repeat: true
                    onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
                }
            }

            Column {
                Layout.alignment: Qt.AlignVCenter
                spacing: Theme.Theme.spacingTiny

                Text {
                    text: Qt.formatDate(new Date(), "dddd")
                    color: Theme.Theme.primary
                    font.pixelSize: Theme.Theme.fontSizeLarge
                    font.bold: true
                }
                Text {
                    id: dateText
                    text: Qt.formatDate(new Date(), "MMMM d, yyyy")
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeMedium

                    Timer {
                        interval: 60000
                        running: overviewTab.visible
                        repeat: true
                        onTriggered: dateText.text = Qt.formatDate(new Date(), "MMMM d, yyyy")
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                width: ipLabel.implicitWidth + Theme.Theme.spacingLarge * 2
                height: Theme.Theme.buttonHeight
                radius: Theme.Theme.radiusPill
                color: Theme.Theme.surface
                border.color: Theme.Theme.border
                border.width: Theme.Theme.borderWidth

                Text {
                    id: ipLabel
                    anchors.centerIn: parent
                    text: Services.NetworkService.ipv4
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeCaption
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: Theme.Theme.borderWidth
            color: Theme.Theme.border
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.Theme.spacingMedium

            Loader {
                id: calendarLoader
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: item ? item.width : 0
                Layout.preferredHeight: item ? item.height : 0
                source: "DashCalendar.qml"
            }

            DashOverviewCards {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
            }
        }

        DashResources {
            Layout.fillWidth: true
        }

        DashNowPlaying {
            Layout.fillWidth: true
        }
    }
}
