import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Wayland
import qs.theme as QsTheme
import "ColorUtils.js" as ColorUtils

Item {
    id: overlay
    anchors.fill: parent

    required property var screenData
    property int formatIndex: 0
    property bool active: false
    property bool ready: false

    onActiveChanged: {
        if (active) resetCapture();
        else { ready = false; capTimer.running = false; }
    }

    function resetCapture() {
        ready = false;
        capTimer.tries = 0;
        capTimer.running = true;
    }

    function resample() {
        sampleCanvas.targetX = Math.floor(mouseArea.mouseX);
        sampleCanvas.targetY = Math.floor(mouseArea.mouseY);
        sampleCanvas.requestPaint();
    }
    property int sampledR: 255
    property int sampledG: 255
    property int sampledB: 255
    property int sampledA: 255
    property color sampledColor: Qt.rgba(sampledR / 255, sampledG / 255, sampledB / 255, sampledA / 255)

    readonly property string formattedColorValue: ColorUtils.formatColor(sampledR, sampledG, sampledB, sampledA, formatIndex)
    readonly property string formatLabelText: ColorUtils.getFormatLabel(formatIndex)

    signal copyRequested(string value)
    signal deactivateRequested()
    signal formatChanged(int newFormat)

    function cycleFormat(dir) {
        var count = ColorUtils.FORMAT_COUNT;
        var next = (formatIndex + dir % count + count) % count;
        formatIndex = next;
        overlay.formatChanged(next);
    }

    function doGrab() {
        if (!screencopy.hasContent) return;
        screencopy.grabToImage(function(result) {
            if (result && result.url) {
                grabImage.source = result.url;
            }
        });
    }

    // ──── Full-Screen Screencopy ────
    // Hidden (opacity 0) until the compositor has delivered a few clean frames,
    // same approach as screenshot/ScreenshotOverlay.qml.
    Item {
        id: scene
        anchors.fill: parent
        opacity: overlay.ready ? 1 : 0

        ScreencopyView {
            id: screencopy
            anchors.fill: parent
            captureSource: overlay.screenData
            live: false
            paintCursor: false
            layer.enabled: true
        }
    }

    Timer {
        id: capTimer
        interval: 50
        repeat: true
        running: false
        property int tries: 0
        onTriggered: {
            tries += 1;
            screencopy.captureFrame();
            if (tries >= 4 && screencopy.hasContent) {
                running = false;
                overlay.doGrab();
                overlay.ready = true;
            } else if (tries > 60) {
                running = false;
                console.warn("[ColorPicker] screen capture timed out, no frame from compositor");
                overlay.deactivateRequested();
            }
        }
    }

    Image {
        id: grabImage
        visible: false
        onStatusChanged: {
            if (status === Image.Ready) overlay.resample();
        }
    }

    // ──── Hidden Canvas for Pixel Sampling ────
    Canvas {
        id: sampleCanvas
        width: 1
        height: 1
        visible: false

        property int targetX: 0
        property int targetY: 0

        onPaint: {
            if (grabImage.status !== Image.Ready) return;
            var ctx = getContext("2d");
            try {
                var scaleX = grabImage.implicitWidth > 0 && overlay.width > 0 ? grabImage.implicitWidth / overlay.width : 1;
                var scaleY = grabImage.implicitHeight > 0 && overlay.height > 0 ? grabImage.implicitHeight / overlay.height : 1;
                var tx = Math.max(0, Math.min(Math.floor(targetX * scaleX), Math.round(grabImage.implicitWidth || overlay.width) - 1));
                var ty = Math.max(0, Math.min(Math.floor(targetY * scaleY), Math.round(grabImage.implicitHeight || overlay.height) - 1));
                ctx.drawImage(grabImage, tx, ty, 1, 1, 0, 0, 1, 1);
                var imgData = ctx.getImageData(0, 0, 1, 1);
                var d = imgData.data;
                overlay.sampledR = d[0];
                overlay.sampledG = d[1];
                overlay.sampledB = d[2];
                overlay.sampledA = d[3];
            } catch (e) {
                console.warn("[ColorPicker] sampleCanvas paint error:", e);
            }
        }
    }

    // ──── Mouse Event Handling ────
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: overlay.ready
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.CrossCursor

        onPositionChanged: (mouse) => {
            loupe.cux = mouse.x;
            loupe.cuy = mouse.y;
            sampleCanvas.targetX = Math.floor(mouse.x);
            sampleCanvas.targetY = Math.floor(mouse.y);
            sampleCanvas.requestPaint();
        }

        onWheel: (wheel) => {
            if (wheel.angleDelta.y > 0 || wheel.angleDelta.x < 0) {
                overlay.cycleFormat(-1);
            } else if (wheel.angleDelta.y < 0 || wheel.angleDelta.x > 0) {
                overlay.cycleFormat(1);
            }
        }

        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) {
                overlay.copyRequested(overlay.formattedColorValue);
            } else if (mouse.button === Qt.RightButton) {
                overlay.deactivateRequested();
            }
        }
    }

    // ──── Keyboard Navigation ────
    FocusScope {
        id: keyScope
        anchors.fill: parent
        focus: true

        Component.onCompleted: keyScope.forceActiveFocus()

        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Left || e.key === Qt.Key_Up) {
                overlay.cycleFormat(-1);
                e.accepted = true;
            } else if (e.key === Qt.Key_Right || e.key === Qt.Key_Down) {
                overlay.cycleFormat(1);
                e.accepted = true;
            } else if (e.key === Qt.Key_Escape) {
                overlay.deactivateRequested();
                e.accepted = true;
            }
        }
    }

    // ──── Loupe (Magnifier Preview) ────
    Item {
        id: loupe
        enabled: false

        // Enlarged preview box as requested
        readonly property int box: 170
        readonly property real zoom: 10
        readonly property int gridSpan: Math.round(box / zoom)
        readonly property int halfGrid: Math.floor(gridSpan / 2)
        readonly property real margin: 24

        property real cux: mouseArea.mouseX
        property real cuy: mouseArea.mouseY

        readonly property int targetPx: Math.floor(cux)
        readonly property int targetPy: Math.floor(cuy)

        readonly property bool flipX: cux + margin + box > overlay.width
        readonly property bool flipY: cuy + margin + box + 60 > overlay.height

        function place(flip, cursor, extent, offset) {
            var pos = flip ? cursor - margin - box : cursor + margin;
            return Math.max(0, Math.min(pos, extent - (box + offset)));
        }

        width: box
        height: box
        x: place(flipX, cux, overlay.width, 0)
        y: place(flipY, cuy, overlay.height, 60)

        visible: overlay.ready && mouseArea.containsMouse
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        // Outer Dark Shadow Container for High Contrast
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: 18
            color: "transparent"
            border.color: Qt.rgba(0, 0, 0, 0.45)
            border.width: 3
        }

        // Loupe Zoom Content Clip
        Item {
            id: loupeClip
            anchors.fill: parent

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: loupe.box
                    height: loupe.box
                    radius: 16
                    antialiasing: true
                }
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(QsTheme.Theme.background.r, QsTheme.Theme.background.g, QsTheme.Theme.background.b, 0.75)
            }

            ShaderEffectSource {
                anchors.fill: parent
                sourceItem: screencopy
                live: true
                recursive: false
                smooth: false
                sourceRect: Qt.rect(loupe.targetPx - loupe.halfGrid,
                                     loupe.targetPy - loupe.halfGrid,
                                     loupe.gridSpan,
                                     loupe.gridSpan)
            }

            // Horizontal Crosshair Line in Sampled Color
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                width: 1
                height: parent.height
                color: Qt.rgba(overlay.sampledColor.r, overlay.sampledColor.g, overlay.sampledColor.b, 0.85)
            }

            // Vertical Crosshair Line in Sampled Color
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: 0
                height: 1
                width: parent.width
                color: Qt.rgba(overlay.sampledColor.r, overlay.sampledColor.g, overlay.sampledColor.b, 0.85)
            }

            // Central Targeted Pixel Highlight Box in Sampled Color
            Rectangle {
                anchors.centerIn: parent
                width: loupe.zoom
                height: loupe.zoom
                color: "transparent"
                border.color: overlay.sampledColor
                border.width: 1.5
                antialiasing: true
            }
        }

        // Outer Loupe Border in Sampled Color
        Rectangle {
            anchors.fill: parent
            radius: 16
            color: "transparent"
            border.color: overlay.sampledColor
            border.width: 2.5
            antialiasing: true
        }

        // ──── Color Value & Format Pill Badge ────
        Rectangle {
            id: valuePill
            anchors.horizontalCenter: loupe.horizontalCenter
            anchors.top: loupe.bottom
            anchors.topMargin: 8
            width: pillLayout.implicitWidth + 20
            height: 32
            radius: QsTheme.Theme.radiusPill
            color: Qt.rgba(QsTheme.Theme.surface.r, QsTheme.Theme.surface.g, QsTheme.Theme.surface.b, 0.92)
            border.color: overlay.sampledColor
            border.width: 1.5

            Row {
                id: pillLayout
                anchors.centerIn: parent
                spacing: 8

                // Swatch Circle showing Sampled Color
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 7
                    color: overlay.sampledColor
                    border.color: Qt.rgba(1, 1, 1, 0.4)
                    border.width: 1
                }

                // Format Label Badge (e.g. HEX, RGB, HSL)
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: formatText.implicitWidth + 8
                    height: 18
                    radius: 4
                    color: Qt.rgba(overlay.sampledColor.r, overlay.sampledColor.g, overlay.sampledColor.b, 0.25)
                    border.color: overlay.sampledColor
                    border.width: 1

                    Text {
                        id: formatText
                        anchors.centerIn: parent
                        text: overlay.formatLabelText
                        color: overlay.sampledColor
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                // Formatted Color Value Text
                Text {
                    id: valText
                    anchors.verticalCenter: parent.verticalCenter
                    text: overlay.formattedColorValue
                    color: QsTheme.Theme.text
                    font.family: "monospace"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }
    }
}
