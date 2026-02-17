import QtQuick

QtObject {
    readonly property color background: "#161217"
    readonly property color textOnBackground: "#e8e0e8"
    readonly property color surface: "#161217"
    readonly property color textOnSurface: "#e8e0e8"
    readonly property color surfaceVariant: "#4b454d"
    readonly property color textOnSurfaceVariant: "#cdc3ce"
    readonly property color primary: "#deb8f7"
    readonly property color textOnPrimary: "#402357"
    readonly property color secondary: "#d1c1d9"
    readonly property color textOnSecondary: "#372c3f"
    readonly property color errorColor: "#ffb4ab"
    readonly property color textOnError: "#690005"
    readonly property color outline: "#968e98"
    readonly property color shadow: "#000000"
    readonly property color text: textOnBackground
    readonly property color textMuted: textOnSurfaceVariant
    readonly property color textSecondary: secondary
    readonly property color accent: primary
    readonly property color hover: surfaceVariant
}
