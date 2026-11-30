import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: updateManager

    visible: false

    property string timeSinceCheck: "Just now"

    function updateTimeSinceCheck() {
        var now = new Date();
        var diff = Math.floor((now - Services.UpdateService.lastCheckTime) / 1000);
        if (diff < 60) {
            timeSinceCheck = "Just now";
        } else if (diff < 3600) {
            var mins = Math.floor(diff / 60);
            timeSinceCheck = mins + (mins === 1 ? " minute ago" : " minutes ago");
        } else {
            var hours = Math.floor(diff / 3600);
            timeSinceCheck = hours + (hours === 1 ? " hour ago" : " hours ago");
        }
    }

    Timer {
        interval: 60000
        running: updateManager.visible
        repeat: true
        onTriggered: updateTimeSinceCheck()
    }

    onVisibleChanged: if (visible) updateTimeSinceCheck()

    ListModel { id: updateModel }

    property var _cachedUpdates: Services.UpdateService.updateList
    on_CachedUpdatesChanged: {
        updateModel.clear();
        for (var i = 0; i < _cachedUpdates.length; i++) {
            var item = _cachedUpdates[i];
            updateModel.append({
                "name": item.name,
                "old_ver": item.old_ver,
                "new_ver": item.new_ver,
                "repo": item.repo,
                "selected": false
            });
        }
    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-update-manager"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: updateManager.visible = false
    }

    Rectangle {
        id: centerRect
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: Theme.Theme.panelWidth
        height: Theme.Theme.panelHeight

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) updateManager.visible = false;
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }

        property int _selectionKey: 0

        Column {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            Text {
                text: "Available Updates (" + Services.UpdateService.updateList.length + ")"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeHeader
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                text: "Last checked: " + updateManager.timeSinceCheck
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeSmall
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }

            ListView {
                id: updateList
                width: parent.width
                height: parent.height - y - Theme.Theme.buttonHeight - Theme.Theme.spacingMedium * 2
                clip: true
                spacing: Theme.Theme.spacingSmall

                model: updateModel

                delegate: Rectangle {
                    width: ListView.view.width
                    height: Theme.Theme.launcherItemHeight - 10
                    color: delegateMouseArea.containsMouse ? Theme.Theme.surfaceVariant : Theme.Theme.surface
                    radius: Theme.Theme.radiusMedium

                    MouseArea {
                        id: delegateMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            model.selected = !model.selected
                            centerRect._selectionKey++
                        }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: Theme.Theme.spacingSmall
                        spacing: Theme.Theme.spacingMedium

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Theme.Theme.badgeSize + 4
                            height: Theme.Theme.badgeSize + 4
                            radius: Theme.Theme.radiusSmall
                            color: "transparent"
                            border.color: model.selected ? Theme.Theme.primary : Theme.Theme.textMuted
                            border.width: 1

                            Rectangle {
                                anchors.centerIn: parent
                                width: Theme.Theme.badgeSize - 4
                                height: Theme.Theme.badgeSize - 4
                                radius: Theme.Theme.radiusTiny
                                color: Theme.Theme.primary
                                visible: model.selected
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰏗"
                            color: Theme.Theme.primary
                            font.pixelSize: Theme.Theme.iconFontSize
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - (Theme.Theme.badgeSize + 4) - Theme.Theme.iconFontSize - Theme.Theme.spacingMedium

                            Text {
                                text: model.name || ""
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                font.bold: true
                            }

                            Text {
                                text: (model.old_ver || "") + " -> " + (model.new_ver || "")
                                color: Theme.Theme.textMuted
                                font.pixelSize: Theme.Theme.fontSizeSmall
                            }
                        }
                    }
                }

                Text {
                    visible: updateList.count === 0
                    anchors.centerIn: parent
                    text: "System is up to date"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeDate
                }
            }

            Rectangle {
                width: parent.width
                height: Theme.Theme.buttonHeight

                property int selectedCount: {
                    var _ = centerRect._selectionKey;
                    var count = 0;
                    for (var i = 0; i < updateModel.count; i++) {
                        if (updateModel.get(i).selected) count++;
                    }
                    return count;
                }

                property bool hasUpdates: updateModel.count > 0

                color: hasUpdates ? Theme.Theme.primary : Theme.Theme.surfaceVariant
                radius: Theme.Theme.radiusMedium

                Text {
                    anchors.centerIn: parent
                    text: !parent.hasUpdates ? "No Updates Available" :
                          (parent.selectedCount > 0 ? "Update Selected (" + parent.selectedCount + ")" : "Update All")
                    color: parent.hasUpdates ? Theme.Theme.primaryText : Theme.Theme.textMuted
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: parent.hasUpdates
                    cursorShape: parent.hasUpdates ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        var selectedPackages = [];
                        if (parent.selectedCount > 0) {
                            for (var i = 0; i < updateModel.count; i++) {
                                if (updateModel.get(i).selected) {
                                    selectedPackages.push(updateModel.get(i).name);
                                }
                            }
                        }
                        Services.UpdateService.runUpdates(selectedPackages);
                        updateManager.visible = false;
                    }
                }
            }
        }
    }
}
