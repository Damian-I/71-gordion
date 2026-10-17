import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
    id: root

    property bool active: false
    property int currentFormatIndex: 0

    function activate() {
        active = true;
    }

    function deactivate() {
        active = false;
    }

    function toggle() {
        active = !active;
    }

    IpcHandler {
        target: "ColorPicker"
        function activate() { root.activate(); }
        function deactivate() { root.deactivate(); }
        function toggle() { root.toggle(); }
    }

    Process {
        id: copyProcess
        function copyColor(val) {
            command = ["qs-tools", "colorpicker", "copy", "--value", val];
            running = true;
        }
    }

    function handleCopy(val) {
        copyProcess.copyColor(val);
        deactivate();
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: root.active

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "colorpicker"

            ColorPickerOverlay {
                anchors.fill: parent
                screenData: win.modelData
                formatIndex: root.currentFormatIndex
                active: root.active

                onFormatChanged: (newFormat) => {
                    root.currentFormatIndex = newFormat;
                }

                onCopyRequested: (val) => {
                    root.handleCopy(val);
                }

                onDeactivateRequested: {
                    root.deactivate();
                }
            }
        }
    }
}
