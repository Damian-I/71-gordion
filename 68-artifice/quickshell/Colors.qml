import QtQuick

QtObject {
    readonly property color background: "#101417"
    readonly property color textOnBackground: "#e0e3e8"
    readonly property color surface: "#101417"
    readonly property color textOnSurface: "#e0e3e8"
    readonly property color surfaceVariant: "#41474d"
    readonly property color textOnSurfaceVariant: "#c1c7ce"
    readonly property color primary: "#96cdf8"
    readonly property color textOnPrimary: "#00344e"
    readonly property color secondary: "#b7c9d9"
    readonly property color textOnSecondary: "#22323f"
    readonly property color errorColor: "#ffb4ab"
    readonly property color textOnError: "#690005"
    readonly property color outline: "#8b9198"
    readonly property color shadow: "#000000"
    readonly property color text: textOnBackground
    readonly property color textMuted: textOnSurfaceVariant
    readonly property color textSecondary: secondary
    readonly property color accent: primary
    readonly property color hover: surfaceVariant
}
