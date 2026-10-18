import QtQuick
import QtQuick.Layouts
import qs.theme as Theme

Rectangle {
    id: root

    property string label: ""
    property string detail: ""
    property bool active: false
    property bool navigates: false

    signal activated()

    Layout.fillWidth: true
    implicitHeight: 36
    radius: Theme.Theme.radiusMedium
    color: root.active ? Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.15)
        : rowMouse.containsMouse ? Theme.Theme.hover : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.Theme.spacingMedium
        anchors.rightMargin: Theme.Theme.spacingMedium
        spacing: Theme.Theme.spacingSmall

        Text {
            Layout.fillWidth: true
            text: root.label
            color: root.active ? Theme.Theme.primary : Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeBody
            font.bold: root.active
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            visible: root.detail.length > 0
            text: root.detail
            color: root.active ? Theme.Theme.primary : Theme.Theme.textMuted
            font.pixelSize: Theme.Theme.fontSizeSmall
            font.bold: root.active
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            visible: root.navigates
            text: "›"
            color: Theme.Theme.textMuted
            font.pixelSize: Theme.Theme.fontSizeMedium
            verticalAlignment: Text.AlignVCenter
        }
    }

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
