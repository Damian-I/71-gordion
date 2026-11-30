import QtQuick
import Quickshell.Io
import qs.services as Services

pragma Singleton

Item {
    id: theme
    visible: false

    // ──── Wallpaper Transition ────
    property int wallpaperTransitionDuration: 800

    // ──── Dynamic Colors (loaded from theme_colors.json via matugen) ────
    property color background: "#0f131c"
    property color surface: "#0f131c"
    property color surfaceVariant: "#424751"

    property color primary: "#a9c7ff"
    property color primaryText: "#003064"

    property color text: "#dfe2ef"
    property color textMuted: "#c2c6d3"
    property color textSecondary: "#bfc4eb"

    property color accent: "#a9c7ff"
    property color error: "#ffb4ab"
    property color live: "#FF4B4B"
    property color border: "#8c919c"
    property color hover: "#424751"

    // ──── Path to theme_colors.json ────
    readonly property string themeColorsPath: {
        var p = Qt.resolvedUrl("theme_colors.json").toString();
        return p.replace("file://", "");
    }

    // ──── Load colors from parsed JSON ────
    function loadTheme(colors) {
        if (!colors) return;

        background = colors.background || background;
        surface = colors.surface || surface;
        surfaceVariant = colors.surfaceVariant || surfaceVariant;

        primary = colors.primary || primary;
        primaryText = colors.textOnPrimary || primaryText;

        text = colors.textOnBackground || text;
        textMuted = colors.textOnSurfaceVariant || textMuted;
        textSecondary = colors.secondary || textSecondary;

        accent = colors.primary || accent;
        error = colors.errorColor || error;
        border = colors.outline || border;
        hover = colors.surfaceVariant || hover;

        console.log("[Theme] Colors applied — primary:", primary, "bg:", background);
    }

    // ──── Process to read the JSON file via cat ────
    Process {
        id: readThemeProcess
        command: ["cat", themeColorsPath]
        stdout: SplitParser {
            onRead: data => {
                try {
                    var colors = JSON.parse(data.trim());
                    theme.loadTheme(colors);
                } catch (e) {
                    console.log("[Theme] Error parsing theme_colors.json:", e, "data:", data);
                }
            }
        }
        stderr: SplitParser {
            onRead: data => console.log("[Theme] cat error:", data)
        }
    }

    // ──── Process to generate theme from current wallpaper ────
    Process {
        id: generateThemeProcess
        command: ["qs-tools", "wallpaper", "generate-theme"]
        onExited: {
            theme.reloadTheme();
        }
    }

    // ──── Process to update Discord theme ────
    Process {
        id: updateDiscordProcess
        command: ["qs-tools", "discord", "update"]
    }

    // ──── Opacities ────
    property real overlayOpacity: 0.2
    property real selectionOpacity: 0.15
    property real osdOpacity: 0.9 

    function reloadTheme() {
        readThemeProcess.running = false;
        updateDiscordProcess.running = false;
        reloadDelayTimer.restart();
    }

    Timer {
        id: reloadDelayTimer
        interval: 100
        repeat: false
        onTriggered: {
            readThemeProcess.running = true;
            updateDiscordProcess.running = true;
        }
    }

    Component.onCompleted: {
        readThemeProcess.running = true;
        generateThemeProcess.running = true;
    }

    // ──── Spacing ────
    readonly property int spacingTiny: 2
    readonly property int spacingSmall: 5
    readonly property int spacingMedium: 10
    readonly property int spacingLarge: 15

    // ──── Border Radii ────
    readonly property int radiusSmall: 4
    readonly property int radiusMedium: 6
    readonly property int radiusLarge: 8
    readonly property int radiusXLarge: 12
    readonly property int radiusTiny: 2
    readonly property int radiusPill: 15

    // ──── Typography ────
    readonly property int fontSizeSmall: 10
    readonly property int fontSizeCaption: 11
    readonly property int fontSizeNormal: 12
    readonly property int fontSizeBody: 13
    readonly property int fontSizeMedium: 14
    readonly property int fontSizeSubtitle: 15
    readonly property int fontSizeLarge: 16
    readonly property int fontSizeHeader: 24
    readonly property int fontSizeClock: 48
    readonly property int fontSizeDate: 18

    // ──── Bar ────
    readonly property int barHeight: 30
    readonly property int barPadding: 10
    readonly property int barItemWidth: 30
    readonly property int barItemHeight: 24

    // ──── Workspace ────
    readonly property int workspaceHeight: 24
    readonly property int workspacePadding: 16

    // ──── Panels ────
    readonly property int panelWidth: 500
    readonly property int panelHeight: 600
    readonly property real panelOpacity: 0.95
    readonly property color panelBackground: Qt.rgba(background.r, background.g, background.b, panelOpacity)

    // ──── Notifications ────
    readonly property int notificationWidth: 380
    readonly property int notificationHeight: 100
    readonly property int notificationPopupWidth: 400
    readonly property int notificationPopupMaxHeight: 800
    readonly property int notifLimit: 50

    readonly property int progressBarHeight: 4
    readonly property int progressBarRadius: 2

    // ──── Launcher ────
    readonly property int launcherWidth: 600
    readonly property int launcherHeight: 500
    readonly property int launcherSearchHeight: 50
    readonly property int launcherItemHeight: 60
    readonly property int launcherPadding: 20
    readonly property int launcherGridCellWidth: 120
    readonly property int launcherGridCellHeight: 110
    readonly property int launcherAccentWidth: 3
    readonly property int launcherAccentDotWidth: 16
    readonly property int launcherAccentDotHeight: 3
    readonly property int launcherEmojiSize: 22

    // ──── Mode Colors ────
    readonly property color modeEmoji: "#f5bd2f"
    readonly property color modeWeb: "#5a9af5"
    readonly property color modeScripts: "#9ad65b"

    // ──── Dashboard ────
    readonly property int dashboardWidth: 600
    readonly property int dashboardHeight: 700

    readonly property int overviewCardHeight: 44
    readonly property int overviewCardSpacing: 8
    readonly property int overviewClockSize: 48

    readonly property int mediaCardHeight: 140
    readonly property int mediaArtSize: 80
    readonly property int mediaControlSize: 32

    // ──── Calendar ────
    readonly property int calendarWidth: 300
    readonly property int calendarHeight: 340
    readonly property int calendarHeaderWidth: 30
    readonly property int calendarHeaderHeight: 30
    readonly property int calendarDayWidth: 38
    readonly property int calendarDayHeight: 38
    readonly property int calendarGridSpacing: 2
    readonly property int calendarGridWidth: 38
    readonly property int calendarGridHeight: 38

    readonly property int checkboxSize: 20
    readonly property int checkboxRadius: 4

    // ──── Buttons & Icons ────
    readonly property int buttonHeight: 30
    readonly property int filterButtonHeight: 24
    readonly property int iconSize: 48
    readonly property int appIconSize: 40
    readonly property int iconFontSize: 20
    readonly property int iconButtonSize: 32
    readonly property int iconButtonRadius: 16
    readonly property int copyButtonSize: 28

    // ──── Badges ─────
    readonly property int badgeSize: 16
    readonly property int badgeFontSize: 8
    readonly property int badgeMargin: 2
    readonly property int bellBadgeSize: 16
    readonly property int bellBadgeFontSize: 8
    readonly property int unreadDotSize: 10
    readonly property int unreadDotMargin: -2

    // ──── Misc ────
    readonly property int borderWidth: 1
    readonly property color overlayColor: "#80000000"
    readonly property int animationDuration: 150
    readonly property int systemTrayItemSize: 24
    readonly property int windowTitleMaxWidth: 400
    readonly property int networkWidth: 360

    readonly property int scrollbarWidth: 4
    readonly property int scrollbarRadius: 2

    // ──── Accent Colors ────
    readonly property color audioAccent: "#fab387"
    readonly property color warningAccent: "#f9e2af"

    // ──── Power Menu ────
    readonly property int powerItemHeight: 56
    readonly property int powerMenuWidth: 280

    readonly property int audioDelegateHeight: 60
    readonly property int audioDelegateBorderWidth: 2

    // ──── Standardized Input ────
    readonly property int inputHeight: 36
    readonly property int inputRadius: 8
    readonly property int headerHeight: 40
    readonly property int wallpaperGridSize: 140

    // ──── Control Center ────
    readonly property int controlCenterWidth: 380
    readonly property int controlCenterToggleSize: 72
    readonly property int controlCenterRowHeight: 36
}
