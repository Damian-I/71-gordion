import QtQuick

QtObject {
    readonly property color background: "#1a1110"
    readonly property color textOnBackground: "#f1dfdc"
    readonly property color surface: "#1a1110"
    readonly property color textOnSurface: "#f1dfdc"
    readonly property color surfaceVariant: "#534341"
    readonly property color textOnSurfaceVariant: "#d8c2be"
    readonly property color primary: "#ffb4a8"
    readonly property color textOnPrimary: "#561e16"
    readonly property color secondary: "#e7bdb6"
    readonly property color textOnSecondary: "#442925"
    readonly property color errorColor: "#ffb4ab"
    readonly property color textOnError: "#690005"
    readonly property color outline: "#a08c89"
    readonly property color shadow: "#000000"
    readonly property color text: textOnBackground
    readonly property color textMuted: textOnSurfaceVariant
    readonly property color textSecondary: secondary
    readonly property color accent: primary
    readonly property color hover: surfaceVariant
}
