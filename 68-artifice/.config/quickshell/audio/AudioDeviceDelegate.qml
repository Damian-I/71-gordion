import QtQuick
import Quickshell
import qs.theme as Theme

Rectangle {
    id: delegate
    width: parent ? parent.width : 300
    height: Theme.Theme.audioDelegateHeight
    color: Theme.Theme.surface
    radius: Theme.Theme.radiusMedium

    property string icon: ""
    property string deviceName: ""
    property int volume: 0
    property bool muted: false
    property bool isDefault: false
    property int sinkId: -1
    property bool isHidden: false

    signal volumeSet(int vol)
    signal muteToggled()
    signal setDefault()
    signal hideRequested()
    signal unhideRequested()
    signal moveStream(int mouseX, int mouseY)
    signal requestTooltip(string text, int x, int y)
    signal hideTooltip()

    opacity: delegate.isHidden ? 0.5 : 1.0
    border.color: delegate.isDefault ? Theme.Theme.primary : "transparent"
    border.width: delegate.isDefault ? Theme.Theme.audioDelegateBorderWidth : 0

    property int overdriveLevel: Math.max(0, Math.floor((audioSlider.displayVolume - 1) / 100))

    Row {
        anchors.fill: parent
        anchors.margins: Theme.Theme.spacingMedium
        spacing: Theme.Theme.spacingLarge

        AudioMuteButton {
            anchors.verticalCenter: parent.verticalCenter
            muted: delegate.muted
            icon: delegate.icon
            overdriveLevel: delegate.overdriveLevel
            onClicked: delegate.muteToggled()
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 32 - 15 - (actions.width + 5)
            spacing: 5

            Row {
                width: parent.width
                spacing: 5

                Text {
                    id: deviceNameText
                    text: delegate.deviceName
                    color: Theme.Theme.text
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width - (delegate.isDefault ? 60 : 0)
                }

                Rectangle {
                    visible: delegate.isDefault
                    width: 50
                    height: 14
                    color: Theme.Theme.primary
                    radius: Theme.Theme.radiusSmall
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Default"
                        color: Theme.Theme.background
                        font.pixelSize: Theme.Theme.fontSizeSmall
                        font.bold: true
                    }
                }
            }

            AudioSlider {
                id: audioSlider
                volume: delegate.volume
                muted: delegate.muted
                overdriveLevel: delegate.overdriveLevel
                onMoved: (vol) => delegate.volumeSet(vol)
            }
        }

        AudioDeviceActions {
            id: actions
            anchors.verticalCenter: parent.verticalCenter
            isHidden: delegate.isHidden
            isDefault: delegate.isDefault
            sinkId: delegate.sinkId
            onHideRequested: delegate.hideRequested()
            onUnhideRequested: delegate.unhideRequested()
            onSetDefault: delegate.setDefault()
            onMoveStream: (x, y) => delegate.moveStream(x, y)
            onRequestTooltip: (text, x, y) => delegate.requestTooltip(text, x, y)
            onHideTooltip: delegate.hideTooltip()
        }
    }
}
