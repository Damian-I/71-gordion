import QtQuick

QtObject {
    // Wallpaper Transition
    property int wallpaperTransitionDuration: 800
    
    // Colors - Dynamic
    property color background: "#161217"
    property color surface: "#161217"
    property color surfaceVariant: "#4b454d"
    
    property color primary: "#deb8f7"
    property color primaryText: "#402357"
    
    property color text: "#e8e0e8" // textOnBackground
    property color textMuted: "#cdc3ce" // textOnSurfaceVariant
    property color textSecondary: "#d1c1d9" // secondary
    
    property color accent: "#deb8f7" // primary
    property color error: "#ffb4ab"
    property color border: "#968e98" // outline
    property color hover: "#4b454d" // surfaceVariant
    
    // Helper to load from JSON object
    function loadTheme(colors) {
        if (!colors) return;
        
        background = colors.background || background;
        surface = colors.surface || surface;
        surfaceVariant = colors.surfaceVariant || surfaceVariant;
        
        primary = colors.primary || primary;
        primaryText = colors.textOnPrimary || primaryText;
        
        text = colors.textOnBackground || text;
        textMuted = colors.textOnSurfaceVariant || textMuted;
        textSecondary = colors.textSecondary || colors.secondary || textSecondary;
        
        accent = colors.primary || accent;
        error = colors.errorColor || error;
        border = colors.outline || border;
        hover = colors.surfaceVariant || hover;
    }
    
    // Spacing
    readonly property int spacingSmall: 5
    readonly property int spacingMedium: 10
    readonly property int spacingLarge: 15
    
    // Sizes
    readonly property int radiusSmall: 4
    readonly property int radiusMedium: 6
    readonly property int radiusLarge: 8
    readonly property int radiusXLarge: 12
    
    readonly property int fontSizeSmall: 10
    readonly property int fontSizeNormal: 12
    readonly property int fontSizeMedium: 14
    readonly property int fontSizeLarge: 16
    
    readonly property int fontSizeHeader: 24
    readonly property int fontSizeClock: 48
    readonly property int fontSizeDate: 18
    
    readonly property int barPadding: 10
    readonly property int workspaceHeight: 24
    readonly property int workspacePadding: 16
    readonly property int notificationWidth: 380
    readonly property int notificationHeight: 100
    readonly property int launcherWidth: 600
    readonly property int launcherHeight: 500
    readonly property int launcherSearchHeight: 50
    readonly property int launcherItemHeight: 60
    
    readonly property int dashboardWidth: 600
    readonly property int dashboardHeight: 600


    readonly property int calendarWidth: 300
    readonly property int calendarHeight: 340
    readonly property int calendarHeaderWidth: 30
    readonly property int calendarHeaderHeight: 30
    readonly property int calendarDayWidth: 38
    readonly property int calendarDayHeight: 38
    readonly property int calendarGridSpacing: 2
    readonly property int calendarGridWidth: 38
    readonly property int calendarGridHeight: 38
    
    // UI Constants
    readonly property int borderWidth: 1
    readonly property int barHeight: 30
    readonly property int buttonHeight: 30
    readonly property int filterButtonHeight: 24
    readonly property int iconSize: 48
    readonly property int appIconSize: 40
    readonly property int iconFontSize: 20
    readonly property int spacingTiny: 2
    readonly property int notifLimit: 50
    readonly property int unreadDotSize: 10
    readonly property int unreadDotMargin: -2
    readonly property int copyButtonSize: 28
    readonly property int bellBadgeSize: 16
    readonly property int bellBadgeFontSize: 8
    
    readonly property color overlayColor: "#80000000"
    readonly property int animationDuration: 150
    
    // Refactored Properties
    readonly property int panelWidth: 500
    readonly property int panelHeight: 600
    readonly property real panelOpacity: 0.95
    readonly property color panelBackground: Qt.rgba(background.r, background.g, background.b, panelOpacity)
    
    readonly property int barItemWidth: 30
    readonly property int barItemHeight: 24 // 30 * 0.8
    readonly property int systemTrayItemSize: 24
    
    readonly property int badgeSize: 16 // unreadDotSize + 4
    readonly property int badgeFontSize: 8
    readonly property int badgeMargin: 2
    
    readonly property int launcherPadding: 20 // spacingLarge + 5
    readonly property int windowTitleMaxWidth: 400
    
    readonly property int notificationPopupWidth: 400 // notificationWidth + 20
    readonly property int notificationPopupMaxHeight: 800
    
    readonly property int networkWidth: 360

    // Standardized UI Properties
    readonly property int inputHeight: 36
    readonly property int inputRadius: 8
    readonly property int iconButtonSize: 32
    readonly property int iconButtonRadius: 16
    readonly property int headerHeight: 40
    readonly property int wallpaperGridSize: 140
}
