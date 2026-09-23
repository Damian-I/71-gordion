//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme as Theme
import qs.services as Services
import qs.bar as Bar
import qs.wallpaper as Wallpaper
import qs.notifications as Notifications
import qs.launcher as Launcher
import qs.dashboard as Dashboard
import qs.clipboard as Clipboard
import qs.power as Power
import qs.screenshot as Screenshot
import qs.overview as Overview
import qs.colorpicker as ColorPicker


ShellRoot {
    id: root

    // ──── Per-Screen Windows ────
    Variants {
        model: Quickshell.screens

        Scope {
            id: screenScope
            required property var modelData

            // Wallpaper (background layer, per screen)
            Wallpaper.WallpaperWindow {
                id: wallpaperWindow
                screen: screenScope.modelData
            }

            // Bar (top layer, per screen)
            PanelWindow {
                id: barWindow
                screen: screenScope.modelData

                Connections {
                    target: Services.MonitorService
                    function onMonitorPositionsUpdated() {
                        barWindow.visible = false;
                        wallpaperWindow.visible = false;
                        Qt.callLater(() => {
                            barWindow.visible = true;
                            wallpaperWindow.visible = true;
                        });
                    }
                }

                anchors {
                    top: true
                    left: true
                    right: true
                }

                implicitHeight: Theme.Theme.barHeight
                color: "transparent"

                Bar.Bar {
                    id: bar
                    anchors.fill: parent
                    activeScreen: screenScope.modelData

                    onToggleDashboard: {
                        if (!dashboardLoader.active) {
                            dashboardLoader.active = true;
                        } else if (dashboardLoader.item) {
                            dashboardLoader.item.visible = !dashboardLoader.item.visible;
                        }
                    }
                }
            }

            Loader {
                id: dashboardLoader
                active: false
                onLoaded: if (item) item.visible = true
                sourceComponent: Dashboard.Dashboard {
                    screen: screenScope.modelData
                }
            }

            // Notification Popup (per screen)
            Notifications.NotificationPopup {
                screen: screenScope.modelData
            }

            Power.PowerWarningPopup {
                screen: screenScope.modelData
            }
        }
    }

    // ──── Global Windows (single instance) ────

    Launcher.Launcher {
        id: launcher
    }

    Clipboard.ClipboardManager {
        id: clipboard
    }

    Screenshot.Screenshot {
        id: qsScreenshot
    }

    Overview.Overview {
        id: overview
    }

    ColorPicker.ColorPicker {
        id: colorPicker
    }
}

