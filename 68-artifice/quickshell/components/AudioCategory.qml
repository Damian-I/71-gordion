import QtQuick
import Quickshell
import ".." as Root

Column {
    Root.Theme { id: theme }
    
    id: category
    width: parent.width
    spacing: theme.spacingSmall
    
    property string title: ""
    property var model: null
    property bool expanded: true
    property bool limitHeight: true
    
    signal itemVolumeSet(int id, int vol)
    signal itemMuteToggled(int id)
    signal itemSetDefault(string name)
    signal itemMoveStream(int id, int currentSinkId, int mouseX, int mouseY)
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()
    
    // Header
    Rectangle {
        width: parent.width
        height: 30
        color: "transparent"
        
        Row {
            anchors.fill: parent
            spacing: theme.spacingSmall
            
            Text {
                text: category.title
                color: theme.textSecondary
                font.bold: true
                font.pixelSize: theme.fontSizeMedium
                anchors.verticalCenter: parent.verticalCenter
            }
            
            Text {
                text: category.expanded ? "󰅀" : "󰅂" // Down / Right
                color: theme.textMuted
                font.bold: true
                font.pixelSize: theme.fontSizeMedium
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: category.expanded = !category.expanded
        }
    }
    
    // List
    ListView {
        width: parent.width
        // ~4 items * (60 height + 5 spacing) = 260. Limit max height if enabled.
        height: category.expanded ? (category.limitHeight ? Math.min(contentHeight, 260) : contentHeight) : 0
        visible: height > 0
        clip: true
        model: category.model
        spacing: theme.spacingSmall
        
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        
        delegate: AudioDeviceDelegate {
            width: ListView.view.width
            icon: model.icon
            deviceName: model.name || "Unknown Device"
            volume: model.volume
            muted: model.mute
            isDefault: model.isDefault !== undefined ? model.isDefault : false
            sinkId: model.sink !== undefined ? model.sink : -1
            
            onVolumeSet: (vol) => category.itemVolumeSet(model.id, vol)
            onMuteToggled: category.itemMuteToggled(model.id)
            onSetDefault: category.itemSetDefault(model.raw_name || model.name)
            // Map coordinates from delegate to category
            onMoveStream: (mouseX, mouseY) => {
                 // Map from delegate to category. 
                 // Since we don't have direct mapping, we rely on the fact that AudioControlCenter handles it.
                 // Actually, the coordinates passed up from delegate are already global-ish (mapped to mouseAreaAction).
                 // Wait, I used mapToItem(null, ...) in delegate, so they ARE global (window relative).
                 category.itemMoveStream(model.id, model.sink, mouseX, mouseY)
            }
            onRequestTooltip: (text, x, y) => category.requestTooltip(text, x, y)
            onHideTooltip: category.hideTooltip()
        }
        
        // ScrollBar (Basic visual indicator)
        Rectangle {
            visible: parent.contentHeight > parent.height
            width: 4
            height: parent.visibleArea.heightRatio * parent.height
            y: parent.visibleArea.yPosition * parent.height
            color: theme.surfaceVariant
            radius: 2
            anchors.right: parent.right
            anchors.rightMargin: 2
        }
    }
}
