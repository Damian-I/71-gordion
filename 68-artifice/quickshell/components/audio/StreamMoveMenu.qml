import QtQuick
import Quickshell
import "../../" as Root

Rectangle {
    id: root
    Root.Theme { id: theme }
    
    property var model: null
    property int targetStreamId: -1
    property int currentSinkId: -1
    
    signal sinkSelected(int streamId, int sinkId)
    signal closeRequested()
    
    width: 250
    height: Math.min(listView.contentHeight + 10, 300)
    color: theme.surface
    radius: theme.radiusSmall
    border.color: theme.border
    border.width: 1
    
    // Shadow or elevated look
    z: 100
    
    ListView {
        id: listView
        anchors.fill: parent
        anchors.margins: 5
        model: root.model
        spacing: 2
        
        delegate: Rectangle {
            width: ListView.view.width
            height: 30
            color: mouseArea.containsMouse ? theme.surfaceVariant : "transparent"
            radius: 4
            
            property bool isCurrent: model.id === root.currentSinkId
            
            Row {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 5
                spacing: 10
                
                Text {
                    text: "󰕾"
                    color: isCurrent ? theme.primary : theme.textSecondary
                    font.pixelSize: 16
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Text {
                    text: model.name || "Unknown Output"
                    color: isCurrent ? theme.primary : theme.text
                    font.bold: isCurrent
                    elide: Text.ElideRight
                    width: parent.width - 30
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            
            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.sinkSelected(root.targetStreamId, model.id);
                    root.closeRequested();
                }
            }
        }
    }
}
