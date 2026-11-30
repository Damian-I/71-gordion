import QtQuick
import qs.theme as Theme

Rectangle {
    id: item
    width: parent ? parent.width : 200
    height: Theme.Theme.launcherItemHeight
    radius: Theme.Theme.radiusMedium
    color: isSelected ? Theme.Theme.surfaceVariant : "transparent"

    property bool isSelected: false
    property bool isHovered: false
    property string icon: ""
    property string iconText: ""
    property string title: ""
    property string subtitle: ""
    property string leftBadge: ""
    property color accentColor: Theme.Theme.primary
    property bool useImageIcon: false
    property string imageSource: ""

    signal clicked()
    signal entered()

    // ──── Selection accent bar ────
    Rectangle {
        visible: item.isSelected
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.Theme.launcherAccentWidth
        height: parent.height * 0.5
        radius: Theme.Theme.spacingTiny
        color: item.accentColor

        Behavior on height { NumberAnimation { duration: 100 } }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: item.entered()
        onClicked: item.clicked()

        onContainsMouseChanged: item.isHovered = containsMouse
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: Theme.Theme.spacingLarge
        anchors.rightMargin: Theme.Theme.spacingMedium
        anchors.topMargin: Theme.Theme.spacingSmall
        anchors.bottomMargin: Theme.Theme.spacingSmall
        spacing: Theme.Theme.spacingLarge

        // ──── Icon ────
        Item {
            width: Theme.Theme.appIconSize
            height: Theme.Theme.appIconSize
            anchors.verticalCenter: parent.verticalCenter

            Image {
                id: iconImage
                visible: item.useImageIcon && source !== ""
                anchors.fill: parent
                source: item.imageSource
                sourceSize.width: Theme.Theme.appIconSize
                sourceSize.height: Theme.Theme.appIconSize
                asynchronous: true
            }

            // Fallback or emoji/text icon
            Rectangle {
                visible: !item.useImageIcon || iconImage.status !== Image.Ready
                anchors.fill: parent
                color: item.isSelected ? Qt.rgba(item.accentColor.r, item.accentColor.g, item.accentColor.b, Theme.Theme.selectionOpacity) : Theme.Theme.surfaceVariant
                radius: Theme.Theme.radiusSmall

                Text {
                    anchors.centerIn: parent
                    text: item.icon !== "" ? item.icon : item.iconText
                    color: item.icon !== "" ? Theme.Theme.text : Theme.Theme.text
                    font.pixelSize: item.icon !== "" ? Theme.Theme.launcherEmojiSize : Theme.Theme.iconFontSize
                    font.bold: item.icon === ""
                }
            }
        }

        // ──── Text content ────
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.Theme.spacingTiny
            width: parent.width - Theme.Theme.appIconSize - Theme.Theme.spacingLarge * 2

            Row {
                spacing: Theme.Theme.spacingSmall
                
                Rectangle {
                    visible: item.leftBadge !== ""
                    width: visible ? badgeText.implicitWidth + Theme.Theme.spacingMedium + 2 : 0
                    height: Theme.Theme.iconFontSize
                    radius: Theme.Theme.radiusSmall
                    color: Qt.rgba(item.accentColor.r, item.accentColor.g, item.accentColor.b, Theme.Theme.selectionOpacity)

                    Text {
                        id: badgeText
                        anchors.centerIn: parent
                        text: item.leftBadge
                        color: item.accentColor
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        font.bold: true
                    }
                }

                Text {
                    text: item.title
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeMedium
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.parent.width - (item.leftBadge !== "" ? 60 : 0)
                }
            }

            Text {
                text: item.subtitle
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeNormal
                visible: text.length > 0
                elide: Text.ElideRight
                width: parent.width
            }
        }
    }
}
