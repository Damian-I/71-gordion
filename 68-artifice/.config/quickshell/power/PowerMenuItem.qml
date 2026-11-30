import QtQuick
import qs.theme as Theme

Rectangle {
    id: menuItem
    width: parent ? parent.width : 200
    height: Theme.Theme.powerItemHeight
    radius: Theme.Theme.radiusMedium
    color: armed ? menuItem.accentColor
         : itemMouseArea.containsMouse ? Theme.Theme.surfaceVariant
         : Theme.Theme.surface
    clip: true

    property string label: ""
    property string icon: ""
    property color accentColor: Theme.Theme.primary
    property int confirmDuration: 1200  // ms to hold hover
    property bool armed: false

    signal triggered()

    Behavior on color { ColorAnimation { duration: Theme.Theme.animationDuration } }

    // ──── Progress fill (hover-to-arm) ────
    Rectangle {
        id: progressFill
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 0
        radius: Theme.Theme.radiusMedium
        color: menuItem.accentColor
        opacity: menuItem.armed ? 0 : 0.25
        visible: !menuItem.armed
    }

    // ──── Confirm timer ────
    Timer {
        id: confirmTimer
        interval: 16  // ~60fps
        repeat: true
        property real elapsed: 0

        onTriggered: {
            elapsed += interval;
            progressFill.width = (elapsed / menuItem.confirmDuration) * menuItem.width;

            if (elapsed >= menuItem.confirmDuration) {
                confirmTimer.stop();
                menuItem.armed = true;
            }
        }
    }

    // ──── Content ────
    Row {
        anchors.centerIn: parent
        spacing: Theme.Theme.spacingMedium

        Text {
            text: menuItem.icon
            color: menuItem.armed ? Theme.Theme.background
                 : itemMouseArea.containsMouse ? menuItem.accentColor
                 : Theme.Theme.text
            font.pixelSize: Theme.Theme.launcherEmojiSize
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color { ColorAnimation { duration: Theme.Theme.animationDuration } }
        }

        Text {
            text: menuItem.armed ? "Click to " + menuItem.label : menuItem.label
            color: menuItem.armed ? Theme.Theme.background
                 : itemMouseArea.containsMouse ? menuItem.accentColor
                 : Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeNormal
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    // ──── Interaction ────
    MouseArea {
        id: itemMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: menuItem.armed ? Qt.PointingHandCursor : Qt.ArrowCursor

        onEntered: {
            if (!menuItem.armed) {
                confirmTimer.elapsed = 0;
                progressFill.width = 0;
                confirmTimer.start();
            }
        }

        onExited: {
            confirmTimer.stop();
            confirmTimer.elapsed = 0;
            progressFill.width = 0;
            menuItem.armed = false;
        }

        onClicked: {
            if (menuItem.armed) {
                menuItem.triggered();
            }
        }
    }

    // Reset when parent becomes invisible
    onVisibleChanged: {
        if (!visible) {
            confirmTimer.stop();
            confirmTimer.elapsed = 0;
            progressFill.width = 0;
            armed = false;
        }
    }
}
