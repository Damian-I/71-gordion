import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../" as Root

Column {
    Root.Theme { id: theme }
    
    id: category
    width: parent.width
    spacing: theme.spacingSmall
    
    property string title: ""
    property var model: null
    property bool expanded: true
    property bool limitHeight: true
    property bool showHidden: false
    signal toggleShowHidden()
    
    signal itemVolumeSet(int id, int vol)
    signal itemMuteToggled(int id)
    signal itemSetDefault(string name)
    signal itemHideRequested(string name)
    signal itemUnhideRequested(string name)
    signal itemMoveStream(int id, int currentSinkId, int mouseX, int mouseY)
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()
    
    // Header
    Rectangle {
        width: parent.width
        height: theme.buttonHeight
        color: "transparent"
        
        RowLayout {
            anchors.fill: parent
            spacing: theme.spacingSmall
            
            // Expand Toggle (Text + Icon)
            Item {
                Layout.fillHeight: true
                width: rowInner.implicitWidth
                
                RowLayout {
                    id: rowInner
                    anchors.fill: parent
                    spacing: theme.spacingSmall
                    
                    Text {
                        text: category.title
                        color: theme.textSecondary
                        font.bold: true
                        font.pixelSize: theme.fontSizeMedium
                        Layout.alignment: Qt.AlignVCenter
                    }
                    
                    Text {
                        text: category.expanded ? "󰅀" : "󰅂"
                        color: theme.textMuted
                        font.bold: true
                        font.pixelSize: theme.fontSizeMedium
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
                
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: category.expanded = !category.expanded
                }
            }
            
            Item { Layout.fillWidth: true } // Spacer
            
            // Show Hidden Toggle
            Rectangle {
                width: theme.iconButtonSize
                height: theme.iconButtonSize
                radius: theme.radiusMedium
                color: mouseAreaHidden.containsMouse ? theme.surfaceVariant : "transparent"
                Layout.alignment: Qt.AlignVCenter
                visible: category.expanded
                
                Text {
                    anchors.centerIn: parent
                    text: category.showHidden ? "󰈈" : "󰈉" // Eye / Eye-off
                    color: category.showHidden ? theme.primary : theme.textMuted
                    font.pixelSize: 16
                }
                
                MouseArea {
                    id: mouseAreaHidden
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: category.toggleShowHidden()
                    
                    onEntered: {
                        var globalPos = mouseAreaHidden.mapToItem(null, mouseAreaHidden.width/2, 0);
                        category.requestTooltip(category.showHidden ? "Hide Hidden Devices" : "Show Hidden Devices", globalPos.x, globalPos.y)
                    }
                    onExited: category.hideTooltip()
                }
            }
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
            isHidden: model.isHidden !== undefined ? model.isHidden : false
            
            onVolumeSet: (vol) => category.itemVolumeSet(model.id, vol)
            onMuteToggled: category.itemMuteToggled(model.id)
            onSetDefault: category.itemSetDefault(model.raw_name || model.name)
            onHideRequested: category.itemHideRequested(model.raw_name || model.name)
            onUnhideRequested: category.itemUnhideRequested(model.raw_name || model.name)
            onMoveStream: (mouseX, mouseY) => category.itemMoveStream(model.id, model.sink, mouseX, mouseY)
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
