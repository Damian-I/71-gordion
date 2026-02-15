import QtQuick
import Quickshell.Io
import ".." as Root

Rectangle {
    Root.Theme { id: theme }
    
    id: updateIcon
    width: theme.barHeight
    height: theme.barHeight * 0.8
    color: mouseArea.containsMouse ? theme.hover : "transparent"
    radius: theme.radiusSmall
    
    // Updates Logic
    property var updateList: []
    property int updateCount: updateList.length
    property bool hasUpdates: updateCount > 0
    property string scriptPath: Qt.resolvedUrl("../scripts/update_checker.py").toString().replace("file://", "")
    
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
    
    Process {
        id: checkUpdates
        command: ["python3", scriptPath, "check"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var updates = JSON.parse(data);
                    updateIcon.updateList = updates;
                } catch (e) {
                    console.log("Failed to parse updates:", e);
                }
            }
        }
    }
    
    UpdateManager {
        id: updateManager
        updates: updateIcon.updateList
        onUpdateFinished: {
            console.log("Refreshing updates...");
            checkUpdates.running = true;
        }
    }
    
    Text {
        anchors.centerIn: parent
        text: "󰚰" // Package icon
        color: hasUpdates ? theme.accent : theme.text
        font.pixelSize: theme.fontSizeLarge
    }
    
    // Count Badge
    Rectangle {
        visible: hasUpdates
        width: theme.unreadDotSize + 4
        height: theme.unreadDotSize + 4
        radius: height / 2
        color: theme.error
        anchors.top: parent.top
        anchors.topMargin: 2
        anchors.right: parent.right
        anchors.rightMargin: 2
        
        Text {
            anchors.centerIn: parent
            text: updateIcon.updateCount > 99 ? "99+" : updateIcon.updateCount
            color: theme.primaryText
            font.pixelSize: 8
            font.bold: true
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) {
                updateManager.visible = !updateManager.visible;
            } else if (mouse.button === Qt.RightButton) {
                checkUpdates.running = true; // Manual refresh
            }
        }
    }
}
