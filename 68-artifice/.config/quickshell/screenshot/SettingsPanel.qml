import QtQuick
import QtQuick.Layouts
import qs.theme as QsTheme

Item {
    id: panel

    signal closeRequested()

    readonly property color glassBg: QsTheme.Theme.panelBackground
    readonly property color glassBorder: QsTheme.Theme.border
    readonly property color accent: QsTheme.Theme.accent
    readonly property color idle: QsTheme.Theme.textMuted

    readonly property int arrow: 7
    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight + arrow

    transformOrigin: Item.Bottom
    opacity: visible ? 1 : 0
    scale: visible ? 1 : 0.96
    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    component Section: ColumnLayout {
        Layout.fillWidth: true
        spacing: 6
    }

    component Label: Text {
        color: panel.idle
        font.family: "sans-serif"
        font.pixelSize: 13
    }

    component GroupLabel: Text {
        Layout.fillWidth: true
        Layout.bottomMargin: 2
        color: QsTheme.Theme.textMuted
        font.family: "monospace"
        font.pixelSize: 10
        font.bold: true
        font.letterSpacing: 1.4
        font.capitalization: Font.AllUppercase
    }

    component Value: Text {
        color: panel.accent
        font.family: "monospace"
        font.pixelSize: 13
        font.bold: true
    }

    component Divider: Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        Layout.topMargin: 4
        Layout.bottomMargin: 4
        color: QsTheme.Theme.border
    }

    component Toggle: Item {
        id: tg
        property bool checked: false
        signal toggled(bool v)

        implicitWidth: 38
        implicitHeight: 22

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: tg.checked ? panel.accent : Qt.rgba(1, 1, 1, 0.10)
            border.color: tg.checked ? panel.accent : panel.glassBorder
            border.width: 1
            Behavior on color { ColorAnimation { duration: 120 } }

            Rectangle {
                width: 16
                height: 16
                radius: 8
                anchors.verticalCenter: parent.verticalCenter
                x: tg.checked ? parent.width - width - 3 : 3
                color: "#ffffff"
                Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            }
        }

        TapHandler { onTapped: tg.toggled(!tg.checked) }
    }

    component Slider: Item {
        id: slider
        property int from: 0
        property int to: 100
        property int value: 0
        signal moved(int v)
        signal committed(int v)

        Layout.fillWidth: true
        implicitHeight: 22

        readonly property real frac: to > from ? (value - from) / (to - from) : 0
        readonly property real travel: Math.max(0, width - knob.width)

        function valueAtX(px) {
            var f = travel > 0 ? Math.max(0, Math.min(1, (px - knob.width / 2) / travel)) : 0;
            return Math.round(from + f * (to - from));
        }

        function setFromX(px) {
            var v = slider.valueAtX(px);
            if (v !== value) slider.moved(v);
        }

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Qt.rgba(1, 1, 1, 0.10)

            Rectangle {
                width: parent.width * slider.frac
                height: parent.height
                radius: 2
                color: panel.accent
            }
        }

        Rectangle {
            id: knob
            width: 14
            height: 14
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: slider.frac * slider.travel
            color: drag.active ? panel.accent : "#ffffff"
            border.color: panel.accent
            border.width: 2
        }

        TapHandler {
            onTapped: (p) => {
                slider.setFromX(p.position.x);
                slider.committed(slider.valueAtX(p.position.x));
            }
        }
        DragHandler {
            id: drag
            target: null
            onCentroidChanged: if (active) slider.setFromX(centroid.position.x)
            onActiveChanged: if (!active) slider.committed(slider.value)
        }
    }

    Rectangle {
        id: card
        width: parent.width
        height: parent.height - panel.arrow
        radius: 10
        color: panel.glassBg
        border.color: panel.glassBorder
        border.width: 1
        implicitWidth: 300
        implicitHeight: content.implicitHeight + 32

        ColumnLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                Layout.bottomMargin: 2
                spacing: 9

                Text {
                    text: "screenshot settings"
                    color: "#ffffff"
                    font.family: "sans-serif"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }
                Item { Layout.fillWidth: true }
            }

            GroupLabel { text: "Effects" }

            Section {
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Pixelate" }
                    Item { Layout.fillWidth: true }
                    Value { text: ScreenshotConfig.mosaicFactor }
                }
                Slider {
                    from: 4
                    to: 40
                    value: ScreenshotConfig.mosaicFactor
                    onMoved: (v) => ScreenshotConfig.mosaicFactor = v
                    onCommitted: ScreenshotConfig.save()
                }
            }

            Section {
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Blur" }
                    Item { Layout.fillWidth: true }
                    Value { text: ScreenshotConfig.blurRadius }
                }
                Slider {
                    from: 8
                    to: 128
                    value: ScreenshotConfig.blurRadius
                    onMoved: (v) => ScreenshotConfig.blurRadius = v
                    onCommitted: ScreenshotConfig.save()
                }
            }

            Section {
                RowLayout {
                    Layout.fillWidth: true
                    Label { text: "Zoom" }
                    Item { Layout.fillWidth: true }
                    Value { text: "×" + ScreenshotConfig.zoomFactor.toFixed(1) }
                }
                Slider {
                    from: 15
                    to: 40
                    value: Math.round(ScreenshotConfig.zoomFactor * 10)
                    onMoved: (v) => ScreenshotConfig.zoomFactor = Math.round(v / 5) / 2
                    onCommitted: ScreenshotConfig.save()
                }
            }

            Divider {}

            GroupLabel { text: "Saving" }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Keep a copy on disk" }
                Item { Layout.fillWidth: true }
                Toggle {
                    checked: ScreenshotConfig.copyToDisk
                    onToggled: (v) => { ScreenshotConfig.copyToDisk = v; ScreenshotConfig.save(); }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: "Copy to clipboard on save" }
                Item { Layout.fillWidth: true }
                Toggle {
                    checked: ScreenshotConfig.copyOnSave
                    onToggled: (v) => { ScreenshotConfig.copyOnSave = v; ScreenshotConfig.save(); }
                }
            }
        }
    }

    Canvas {
        width: panel.arrow * 2
        height: panel.arrow
        anchors.top: card.bottom
        anchors.horizontalCenter: card.horizontalCenter
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.beginPath();
            ctx.moveTo(0, 0);
            ctx.lineTo(width, 0);
            ctx.lineTo(width / 2, height);
            ctx.closePath();
            ctx.fillStyle = QsTheme.Theme.panelBackground;
            ctx.fill();
        }
    }

    Item {
        id: keyCatcher
        focus: panel.visible
        Keys.onPressed: (e) => {
            e.accepted = true;
            if (e.key === Qt.Key_Escape) {
                panel.closeRequested();
                return;
            }
        }
    }
}
