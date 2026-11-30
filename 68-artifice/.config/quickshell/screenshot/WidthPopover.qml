import QtQuick
import QtQuick.Layouts
import qs.theme as QsTheme

Item {
    id: pop

    property int selected: 4

    signal picked(int w)

    readonly property int arrow: 7
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight + arrow

    readonly property var widths: [
        { id: 2, dot: 6 },
        { id: 4, dot: 11 },
        { id: 7, dot: 16 }
    ]

    Rectangle {
        id: card
        width: parent.width
        height: parent.height - pop.arrow
        radius: 10
        color: QsTheme.Theme.panelBackground
        border.color: QsTheme.Theme.border
        border.width: 1
        implicitWidth: row.implicitWidth + 20
        implicitHeight: 48

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: pop.widths
                Rectangle {
                    required property var modelData
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    radius: 7
                    readonly property bool sel: pop.selected === modelData.id
                    color: sel ? QsTheme.Theme.accent
                        : (hh.hovered ? Qt.rgba(1, 1, 1, 0.06) : "transparent")

                    Rectangle {
                        anchors.centerIn: parent
                        width: modelData.dot
                        height: modelData.dot
                        radius: width / 2
                        color: parent.sel ? "#ffffff" : QsTheme.Theme.textMuted
                    }

                    HoverHandler { id: hh }
                    TapHandler { onTapped: pop.picked(modelData.id) }
                }
            }
        }
    }

    Canvas {
        width: pop.arrow * 2
        height: pop.arrow
        anchors.bottom: card.top
        anchors.horizontalCenter: card.horizontalCenter
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.beginPath();
            ctx.moveTo(0, height);
            ctx.lineTo(width, height);
            ctx.lineTo(width / 2, 0);
            ctx.closePath();
            ctx.fillStyle = QsTheme.Theme.panelBackground;
            ctx.fill();
        }
    }
}
