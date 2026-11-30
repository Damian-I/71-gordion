import QtQuick
import qs.theme as QsTheme

Rectangle {
    id: btn
    property string icon: ""
    property bool active: false
    property bool dim: false

    signal clicked()

    width: 32
    height: 32
    radius: 7
    color: active
        ? QsTheme.Theme.accent
        : (ma.containsMouse && !dim ? Qt.rgba(1, 1, 1, 0.08) : "transparent")

    Icon {
        anchors.centerIn: parent
        name: btn.icon
        size: 18
        tint: btn.active
            ? "#ffffff"
            : (btn.dim
                ? Qt.rgba(QsTheme.Theme.text.r, QsTheme.Theme.text.g, QsTheme.Theme.text.b, 0.35)
                : QsTheme.Theme.textMuted)
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        enabled: !btn.dim
        onClicked: btn.clicked()
    }
}
