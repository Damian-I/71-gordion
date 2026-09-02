import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: root

    property bool isScroller: Services.LayoutService.isScroller

    width: contentRow.implicitWidth + Theme.Theme.spacingSmall * 2
    height: Theme.Theme.barItemHeight
    radius: Theme.Theme.radiusSmall
    color: isScroller ? Qt.rgba(Theme.Theme.primary.r, Theme.Theme.primary.g, Theme.Theme.primary.b, 0.2) : "transparent"

    Behavior on color {
        ColorAnimation { duration: Theme.Theme.animationDuration }
    }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: Theme.Theme.spacingSmall

        Rectangle {
            width: 6
            height: 6
            radius: 3
            color: isScroller ? Theme.Theme.primary : Theme.Theme.textMuted
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: isScroller ? "SCROLL" : "DWINDLE"
            color: isScroller ? Theme.Theme.primary : Theme.Theme.textMuted
            font.pixelSize: Theme.Theme.fontSizeSmall
            font.bold: true
            font.letterSpacing: 1
            Layout.alignment: Qt.AlignVCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Services.LayoutService.toggleLayout()
    }
}
