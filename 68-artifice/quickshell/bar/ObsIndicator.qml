import QtQuick
import QtQuick.Layouts
import qs.theme as Theme
import qs.services as Services

Rectangle {
    id: obsIndicator

    property bool isRecording: Services.SystemService.obsRecording
    property bool isStreaming: Services.SystemService.obsStreaming
    property bool active: isRecording || isStreaming

    visible: active
    width: active ? contentRow.implicitWidth + Theme.Theme.spacingMedium * 2 : 0
    height: Theme.Theme.barItemHeight
    radius: Theme.Theme.radiusSmall
    color: "transparent"

    Behavior on width {
        NumberAnimation { duration: Theme.Theme.animationDuration }
    }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: Theme.Theme.spacingSmall

        Rectangle {
            width: 8
            height: 8
            radius: 4
            color: Theme.Theme.live
            Layout.alignment: Qt.AlignVCenter

            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: obsIndicator.visible
                NumberAnimation { to: 0.2; duration: 800 }
                NumberAnimation { to: 1.0; duration: 800 }
            }
        }

        Text {
            text: {
                if (obsIndicator.isRecording && obsIndicator.isStreaming) {
                    return "REC • LIVE";
                } else if (obsIndicator.isRecording) {
                    return "REC";
                } else if (obsIndicator.isStreaming) {
                    return "LIVE";
                }
                return "";
            }
            color: Theme.Theme.live
            font.pixelSize: Theme.Theme.fontSizeSmall
            font.bold: true
            font.letterSpacing: 1
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
