import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: root

    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-cheatsheet"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: root.visible = false
        z: -1
    }

    onVisibleChanged: {
        if (visible) {
            Services.CheatSheetService.refresh();
            searchField.text = "";
            searchField.forceActiveFocus();
        }
    }

    Rectangle {
        id: panelContainer
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: 450
        height: Math.min(parent.height - Theme.Theme.spacingLarge * 4, contentColumn.height + Theme.Theme.spacingLarge * 2)

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        Column {
            id: contentColumn
            width: parent.width - Theme.Theme.spacingLarge * 2
            x: Theme.Theme.spacingLarge
            y: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingLarge

            Text {
                text: "Hyprland Cheat Sheet"
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.fontSizeLarge
                font.bold: true
                width: parent.width
                horizontalAlignment: Text.AlignLeft
            }

            TextField {
                id: searchField
                width: parent.width
                placeholderText: "Search bindings..."
                color: Theme.Theme.text
                placeholderTextColor: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeNormal
                leftPadding: Theme.Theme.spacingMedium
                rightPadding: Theme.Theme.spacingMedium
                topPadding: Theme.Theme.spacingSmall
                bottomPadding: Theme.Theme.spacingSmall
                
                background: Rectangle {
                    color: Theme.Theme.surfaceVariant
                    radius: Theme.Theme.radiusSmall
                    border.color: searchField.activeFocus ? Theme.Theme.accent : Theme.Theme.border
                    border.width: Theme.Theme.borderWidth
                }
                
                onTextChanged: Services.CheatSheetService.searchQuery = text
            }

            Rectangle {
                height: 1
                width: parent.width
                color: Theme.Theme.border
                opacity: 0.3
            }

            Rectangle {
                width: parent.width
                height: 400
                color: "transparent"
                clip: true

                ListView {
                    anchors.fill: parent
                    model: Services.CheatSheetService.filteredBindings
                    spacing: Theme.Theme.spacingTiny

                    section.property: "category"
                    section.delegate: Component {
                        Rectangle {
                            width: parent.width
                            height: categoryText.height + Theme.Theme.spacingMedium
                            color: "transparent"
                            Text {
                                id: categoryText
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.bottomMargin: Theme.Theme.spacingTiny
                                text: section
                                color: Theme.Theme.accent
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                font.bold: true
                                opacity: 0.8
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.left: categoryText.right
                                anchors.right: parent.right
                                anchors.leftMargin: Theme.Theme.spacingSmall
                                anchors.bottomMargin: Theme.Theme.spacingTiny + 5
                                height: 1
                                color: Theme.Theme.border
                                opacity: 0.2
                            }
                        }
                    }

                    delegate: Row {
                        width: parent.width
                        height: Math.max(keysText.height, actionText.height) + Theme.Theme.spacingSmall
                        
                        Rectangle {
                            id: keysBadge
                            width: keysText.width + Theme.Theme.spacingMedium
                            height: keysText.height + Theme.Theme.spacingTiny
                            color: Theme.Theme.surfaceVariant
                            radius: Theme.Theme.radiusSmall
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                id: keysText
                                anchors.centerIn: parent
                                text: modelData.keys
                                color: Theme.Theme.text
                                font.pixelSize: Theme.Theme.fontSizeNormal
                                font.family: "Monospace"
                            }
                        }

                        Item { width: Theme.Theme.spacingMedium; height: 1 }

                        Text {
                            id: actionText
                            text: modelData.action
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeNormal
                            anchors.verticalCenter: parent.verticalCenter
                            wrapMode: Text.Wrap
                            width: parent.width - keysBadge.width - Theme.Theme.spacingMedium
                        }
                    }

                    ScrollBar.vertical: ScrollBar {
                        width: Theme.Theme.scrollbarWidth
                        policy: ScrollBar.AsNeeded
                    }
                }
            }
        }
    }
}
