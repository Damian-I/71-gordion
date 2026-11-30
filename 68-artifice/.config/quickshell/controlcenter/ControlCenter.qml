import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import qs.theme as Theme
import qs.services as Services

pragma ComponentBehavior: Bound

PanelWindow {
    id: root

    property var activeScreen

    visible: ccModel.ccVisible
    screen: root.activeScreen

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-controlcenter"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    ControlCenterModel {
        id: ccModel
    }

    function toggle() { ccModel.toggle(); }
    function open() { ccModel.open(); }
    function close() { ccModel.close(); }

    readonly property bool showing: ccModel.ccVisible

    MouseArea {
        anchors.fill: parent
        onPressed: ccModel.close()
        z: -1
    }

    Rectangle {
        id: panel

        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingMedium
        y: Theme.Theme.barHeight + Theme.Theme.spacingSmall

        width: 380
        height: Math.min(contentColumn.implicitHeight + Theme.Theme.spacingLarge * 2,
            parent.height - Theme.Theme.barHeight - Theme.Theme.spacingLarge)

        color: Theme.Theme.background
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        focus: root.visible

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                ccModel.close();
                event.accepted = true;
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Flickable {
            id: flickable
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingLarge
            contentWidth: width
            contentHeight: contentColumn.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            ColumnLayout {
                id: contentColumn
                width: flickable.width
                spacing: Theme.Theme.spacingMedium

                MenuHeader {
                    Layout.fillWidth: true
                    title: pageTitle()
                    showBack: ccModel.page !== "overview"
                    onBackRequested: ccModel.openOverview()
                    onCloseRequested: ccModel.close()
                }

                function pageTitle() {
                    if (ccModel.page === "actions") return "Quick Actions";
                    if (ccModel.page === "appearance") return "Appearance";
                    if (ccModel.page === "depcheck") return "Dependencies";
                    return "Control Center";
                }

                Text {
                    Layout.fillWidth: true
                    visible: ccModel.message.length > 0 && ccModel.page !== "depcheck"
                    text: ccModel.message
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    wrapMode: Text.Wrap
                }

                // ═══════════ OVERVIEW PAGE ═══════════

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: ccModel.page === "overview"
                    spacing: Theme.Theme.spacingMedium

                    QuickToggles {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: Theme.Theme.borderWidth
                        color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
                    }

                    VolumeSection {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: Theme.Theme.borderWidth
                        color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
                    }

                    // ── Media ──
                    MediaSection {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: Theme.Theme.borderWidth
                        color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
                    }

                    // ── Navigation rows ──
                    MenuRow {
                        Layout.fillWidth: true
                        label: "Quick Actions"
                        navigates: true
                        onActivated: ccModel.openActions()
                    }

                    MenuRow {
                        Layout.fillWidth: true
                        label: "Appearance"
                        navigates: true
                        onActivated: ccModel.openAppearance()
                    }

                    MenuRow {
                        Layout.fillWidth: true
                        label: "Keybinds"
                        onActivated: ccModel.openKeybinds(root.activeScreen)
                    }

                    MenuRow {
                        Layout.fillWidth: true
                        label: "System Info"
                        onActivated: ccModel.openInfo(root.activeScreen)
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: Theme.Theme.borderWidth
                        color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
                    }

                    // ── Power Row ──
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.Theme.spacingSmall

                        PowerButton {
                            Layout.fillWidth: true
                            icon: "󰌾"
                            label: "Lock"
                            onActivated: { ccModel.close(); Services.PowerService.lock(); }
                        }
                        PowerButton {
                            Layout.fillWidth: true
                            icon: "󰤄"
                            label: "Sleep"
                            onActivated: { ccModel.close(); Services.PowerService.sleep(); }
                        }
                        PowerButton {
                            Layout.fillWidth: true
                            icon: "󰜉"
                            label: "Reboot"
                            onActivated: Services.PowerService.reboot()
                        }
                        PowerButton {
                            Layout.fillWidth: true
                            icon: "󰐥"
                            label: "Shutdown"
                            onActivated: Services.PowerService.shutdown()
                        }
                    }
                }

                // ═══════════ ACTIONS PAGE ═══════════

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: ccModel.page === "actions"
                    spacing: 2

                    Repeater {
                        model: ccModel.actions

                        MenuRow {
                            required property var modelData

                            Layout.fillWidth: true
                            label: modelData.label
                            enabled: !ccModel.busy
                            onActivated: ccModel.runAction(modelData.id)
                        }
                    }
                }

                // ═══════════ APPEARANCE PAGE ═══════════

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: ccModel.page === "appearance"
                    spacing: Theme.Theme.spacingMedium

                    Text {
                        Layout.fillWidth: true
                        text: "Wallpaper-based theming via matugen"
                        color: Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeSmall
                    }

                    MenuRow {
                        Layout.fillWidth: true
                        label: "Regenerate Theme"
                        detail: "From current wallpaper"
                        onActivated: ccModel.runAction("reload-wallpaper")
                        enabled: !ccModel.busy
                    }

                    MenuRow {
                        Layout.fillWidth: true
                        label: "Open Wallpaper Folder"
                        onActivated: ccModel.runAction("open-wallpapers")
                        enabled: !ccModel.busy
                    }
                }

                // ═══════════ DEPENDENCY CHECK PAGE ═══════════

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: ccModel.page === "depcheck"
                    spacing: Theme.Theme.spacingSmall

                    Repeater {
                        model: ccModel.infoRows.length > 0 ? ccModel.infoRows : []

                        ControlCenterRow {
                            required property var modelData
                            Layout.fillWidth: true
                            title: modelData.label || ""
                            detail: modelData.value || ""
                            status: (modelData.value || "") === "missing" ? "missing" : ""
                        }
                    }
                }
            }
        }
    }

    // ── Utility Detail Window (keybinds / system info) ──
    UtilityDetailWindow {
        controlCenterModel: ccModel
        screen: root.activeScreen
    }

    // ═══════════ INLINE COMPONENTS ═══════════

    component MediaSection: RowLayout {
        readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
        readonly property bool hasTrack: player !== null && player.trackTitle && player.trackTitle.trim() !== ""

        spacing: Theme.Theme.spacingMedium

        Text {
            text: "♫"
            color: Theme.Theme.primary
            font.pixelSize: Theme.Theme.fontSizeMedium
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            Layout.fillWidth: true
            text: {
                if (!parent.hasTrack) return "No media playing";
                var artist = parent.player.trackArtist || "";
                var title = parent.player.trackTitle || "";
                if (artist.length > 0 && title.length > 0) return artist + " — " + title;
                if (title.length > 0) return title;
                return "No media playing";
            }
            color: Theme.Theme.text
            font.pixelSize: Theme.Theme.fontSizeSmall
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        Row {
            spacing: Theme.Theme.spacingSmall

            Repeater {
                model: [
                    { icon: "󰒮", cmd: "previous" },
                    { icon: "󰐊", cmd: "play-pause" },
                    { icon: "󰒭", cmd: "next" }
                ]

                Rectangle {
                    required property var modelData
                    width: 28
                    height: 28
                    radius: Theme.Theme.radiusMedium
                    color: mediaBtnMouse.containsMouse ? Theme.Theme.hover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData.icon
                        color: Theme.Theme.text
                        font.pixelSize: 14
                        font.family: "Symbols Nerd Font"
                    }

                    MouseArea {
                        id: mediaBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mediaProcess.exec(parent.modelData.cmd)
                    }
                }
            }
        }

        Process {
            id: mediaProcess
            function exec(action) {
                command = ["playerctl", action];
                running = true;
            }
        }
    }

    component PowerButton: Rectangle {
        id: pwrBtn

        property string icon: ""
        property string label: ""
        signal activated()

        implicitHeight: 48
        radius: Theme.Theme.radiusMedium
        color: pwrMouse.containsMouse ? Theme.Theme.hover : Theme.Theme.surface
        border.color: Qt.rgba(Theme.Theme.border.r, Theme.Theme.border.g, Theme.Theme.border.b, 0.3)
        border.width: Theme.Theme.borderWidth

        Behavior on color { ColorAnimation { duration: Theme.Theme.animationDuration } }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 2

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: pwrBtn.icon
                color: Theme.Theme.text
                font.pixelSize: Theme.Theme.iconFontSize
                font.family: "Symbols Nerd Font"
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: pwrBtn.label
                color: Theme.Theme.textMuted
                font.pixelSize: 9
            }
        }

        MouseArea {
            id: pwrMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pwrBtn.activated()
        }
    }
}
