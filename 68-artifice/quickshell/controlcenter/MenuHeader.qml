import QtQuick
import QtQuick.Layouts
import qs.theme as Theme

Rectangle {
    id: root

    property string title: "Control Center"
    property bool showBack: false

    signal backRequested()
    signal closeRequested()

    Layout.fillWidth: true
    implicitHeight: Theme.Theme.headerHeight
    color: "transparent"

    RowLayout {
        anchors.fill: parent
        spacing: Theme.Theme.spacingSmall

        Rectangle {
            visible: root.showBack
            Layout.preferredWidth: Theme.Theme.headerHeight
            Layout.preferredHeight: Theme.Theme.headerHeight
            radius: Theme.Theme.radiusMedium
            color: backMouse.containsMouse ? Theme.Theme.hover : "transparent"

            Text {
                anchors.centerIn: parent
                text: "←"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeMedium
                font.bold: true
            }

            MouseArea {
                id: backMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.backRequested()
            }
        }

        Text {
            Layout.fillWidth: true
            text: root.title
            color: Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeLarge
            font.bold: true
            font.letterSpacing: root.showBack ? 1 : 2
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            Layout.preferredWidth: Theme.Theme.headerHeight
            Layout.preferredHeight: Theme.Theme.headerHeight
            radius: Theme.Theme.radiusMedium
            color: closeMouse.containsMouse ? Theme.Theme.hover : "transparent"

            Text {
                anchors.centerIn: parent
                text: "✕"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeNormal
            }

            MouseArea {
                id: closeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.closeRequested()
            }
        }
    }
}
