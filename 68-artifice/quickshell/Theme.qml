import QtQuick

QtObject {
    property var palette: Colors {}

    // Colors
    readonly property color background: palette.background
    readonly property color surface: palette.surface
    readonly property color surfaceVariant: palette.surfaceVariant
    
    readonly property color primary: palette.primary
    readonly property color primaryText: palette.textOnPrimary
    
    readonly property color text: palette.textOnBackground // map to textOnBackground
    readonly property color textMuted: palette.textOnSurfaceVariant // map to textOnSurfaceVariant
    readonly property color textSecondary: palette.textSecondary
    
    readonly property color accent: palette.accent
    readonly property color error: palette.errorColor
    readonly property color border: palette.outline
    readonly property color hover: palette.hover
    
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
    readonly property int popupWidth: 500
    readonly property int popupHeight: 600
    readonly property real popupOpacity: 0.95
    readonly property color popupBackground: Qt.rgba(background.r, background.g, background.b, popupOpacity)
    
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
