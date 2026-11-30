import QtQuick
import QtQuick.Layouts
import qs.theme as Theme

Rectangle {
    id: root

    property string title: ""
    property string detail: ""
    property string status: ""

    readonly property color statusColor: root.status === "missing" ? Theme.Theme.error
        : root.status === "warn" ? Theme.Theme.warningAccent : Theme.Theme.primary

    Layout.fillWidth: true
    implicitHeight: Math.max(42, row.implicitHeight + 16)
    color: Theme.Theme.surface
    border.color: root.status === "missing" ? Theme.Theme.error
        : Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
    border.width: Theme.Theme.borderWidth
    radius: Theme.Theme.radiusMedium

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: Theme.Theme.spacingMedium
        spacing: Theme.Theme.spacingMedium

        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 8
            radius: 4
            color: root.statusColor
            visible: root.status.length > 0
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.title
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeBody
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: root.detail.length > 0
                text: root.detail
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeSmall
                elide: Text.ElideRight
            }
        }
    }
}
