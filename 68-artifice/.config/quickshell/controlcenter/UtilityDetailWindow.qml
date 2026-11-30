import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme

pragma ComponentBehavior: Bound

PanelWindow {
    id: root

    required property var controlCenterModel
    required property var screen

    visible: controlCenterModel.utilityVisible
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-controlcenter-utility"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: root.controlCenterModel.closeUtility()
        z: -1
    }

    function titleForPage() {
        if (controlCenterModel.utilityPage === "keybinds") return "Keybinds";
        return "System Info";
    }

    function rowsForPage() {
        if (controlCenterModel.utilityPage === "keybinds") return controlCenterModel.keybindRows;
        return controlCenterModel.infoRows;
    }

    Rectangle {
        anchors.centerIn: parent
        width: 680
        height: Math.min(500, parent.height - 80)
        color: Theme.Theme.background
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingMedium

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.titleForPage()
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeHeader
                    font.bold: true
                }

                Rectangle {
                    Layout.preferredWidth: 60
                    Layout.preferredHeight: 30
                    radius: Theme.Theme.radiusMedium
                    color: closeBtn.containsMouse ? Theme.Theme.hover : Theme.Theme.surface
                    border.color: Theme.Theme.border
                    border.width: Theme.Theme.borderWidth

                    Text {
                        anchors.centerIn: parent
                        text: "Close"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        font.bold: true
                    }

                    MouseArea {
                        id: closeBtn
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.controlCenterModel.closeUtility()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.controlCenterModel.message.length > 0
                text: root.controlCenterModel.message
                color: Theme.Theme.textMuted
                font.pixelSize: Theme.Theme.fontSizeBody
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: Theme.Theme.spacingSmall
                model: root.rowsForPage()
                boundsBehavior: Flickable.StopAtBounds

                delegate: ControlCenterRow {
                    required property var modelData
                    width: ListView.view.width
                    title: root.controlCenterModel.utilityPage === "keybinds"
                        ? modelData.keys : (modelData.label || "")
                    detail: root.controlCenterModel.utilityPage === "keybinds"
                        ? modelData.description : (modelData.value || "")
                    status: modelData.status || ""
                }
            }
        }

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                root.controlCenterModel.closeUtility();
                event.accepted = true;
            }
        }

        focus: root.visible
    }
}
