import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.theme as Theme
import qs.services as Services

Row {
    id: root
    spacing: Theme.Theme.spacingSmall

    readonly property int groupPadding: 2

    function isSpecial(workspace) {
        return workspace.name.startsWith("special:");
    }

    function isShown(workspace) {
        if (!Hyprland.focusedWorkspace) return false;
        if (workspace.windows === undefined) return true;
        return workspace.windows.length > 0 || workspace.id === Hyprland.focusedWorkspace.id;
    }

    function sortKey(workspace) {
        return root.isSpecial(workspace) ? Number.MAX_SAFE_INTEGER : workspace.id;
    }

    readonly property var groups: {
        const byMonitor = {};
        for (const workspace of Hyprland.workspaces.values) {
            const monitorName = workspace.monitor?.name ?? "";
            (byMonitor[monitorName] = byMonitor[monitorName] ?? []).push(workspace);
        }

        return Object.keys(byMonitor)
            .map(monitorName => ({
                monitor: monitorName,
                workspaces: byMonitor[monitorName].sort((a, b) => root.sortKey(a) - root.sortKey(b))
            }))
            .sort((a, b) => root.sortKey(a.workspaces[0]) - root.sortKey(b.workspaces[0]));
    }

    Repeater {
        model: root.groups

        Rectangle {
            id: group
            required property var modelData

            readonly property bool onFocusedMonitor: Hyprland.focusedMonitor?.name === modelData.monitor

            visible: modelData.workspaces.some(workspace => root.isShown(workspace))
            width: groupRow.width + root.groupPadding * 2
            height: Theme.Theme.workspaceHeight + root.groupPadding * 2
            radius: Theme.Theme.radiusSmall + root.groupPadding
            color: "transparent"
            border.width: Theme.Theme.borderWidth
            border.color: onFocusedMonitor
                ? Theme.Theme.primary
                : Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.4)

            Behavior on border.color {
                ColorAnimation { duration: Theme.Theme.animationDuration }
            }

            Row {
                id: groupRow
                x: root.groupPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.Theme.spacingSmall

                Repeater {
                    model: group.modelData.workspaces

                    Rectangle {
                        required property var modelData

                        visible: root.isShown(modelData)

                        width: visible ? workspaceText.width + Theme.Theme.workspacePadding : 0
                        height: Theme.Theme.workspaceHeight
                        radius: Theme.Theme.radiusSmall

                        property bool isActive: {
                            if (!Hyprland.focusedWorkspace) return false;
                            if (modelData.name.startsWith("special:") && Hyprland.focusedWorkspace.name.startsWith("special:")) {
                                return modelData.name === Hyprland.focusedWorkspace.name;
                            }
                            return modelData.id === Hyprland.focusedWorkspace.id;
                        }

                        color: isActive ? Theme.Theme.primary : Theme.Theme.surface

                        Behavior on color {
                            ColorAnimation { duration: Theme.Theme.animationDuration }
                        }

                        Text {
                            id: workspaceText
                            anchors.centerIn: parent

                            text: {
                                if (modelData.name.startsWith("special:")) {
                                    return modelData.name.substring(8);
                                }
                                return modelData.id;
                            }

                            color: isActive ? Theme.Theme.primaryText : Theme.Theme.text
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            font.bold: isActive
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton

                            onClicked: (mouse) => {
                                if (mouse.button === Qt.RightButton) {
                                    Services.WorkspaceService.toggleOverview()
                                } else {
                                    if (modelData.name.startsWith("special:")) {
                                        Hyprland.dispatch("hl.dsp.workspace.toggle_special(\"" + modelData.name.substring(8) + "\")");
                                    } else {
                                        Hyprland.dispatch("hl.dsp.focus({workspace=\"" + modelData.id + "\"})");
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
