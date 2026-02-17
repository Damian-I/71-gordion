import QtQuick
import Quickshell.Io
import "../../" as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: updateIcon
    width: theme.barItemWidth
    height: theme.barItemHeight
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    // Updates Logic
    property var updateList: []
    property int updateCount: updateList.length
    property bool hasUpdates: updateCount > 0
    property string scriptPath: Qt.resolvedUrl("../../scripts/update_checker.py").toString().replace("file://", "")
    
    Component.onCompleted: {
        checkUpdates.running = true;
    }
    
    // Periodically check for updates (every hour)
    Timer {
        interval: 3600000
        running: true
        repeat: true
        onTriggered: checkUpdates.running = true
    }
    
    property var lastCheckTime: new Date()

    Process {
        id: checkUpdates
        command: ["python3", scriptPath, "check"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var updates = JSON.parse(data);
                    updateIcon.updateList = updates;
                    updateIcon.lastCheckTime = new Date();
                } catch (e) {
                    console.log("Failed to parse updates:", e);
                }
            }
        }
    }
    
    // Expose refresh for external manager
    function refresh() {
        checkUpdates.running = true;
    }

    signal clicked(var mouse)
    
    Text {
        anchors.centerIn: parent
        text: "󰚰" // Package icon
        color: hasUpdates ? theme.accent : theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    // Count Badge
    Rectangle {
        visible: hasUpdates
        width: theme.badgeSize
        height: theme.badgeSize
        radius: height / 2
        color: theme.error
        anchors.top: parent.top
        anchors.topMargin: theme.badgeMargin
        anchors.right: parent.right
        anchors.rightMargin: theme.badgeMargin
        
        Text {
            anchors.centerIn: parent
            text: updateIcon.updateCount > 99 ? "99+" : updateIcon.updateCount
            color: theme.primaryText
            font.pixelSize: theme.badgeFontSize
            font.bold: true
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => updateIcon.clicked(mouse)
    }
}
