import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme as Theme
import qs.services as Services

PanelWindow {
    id: nightlightPanel
    visible: false

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-nightlight-menu"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onPressed: nightlightPanel.visible = false
    }

    Rectangle {
        id: panel
        anchors.right: parent.right
        anchors.rightMargin: Theme.Theme.spacingSmall
        y: Theme.Theme.spacingSmall

        width: 320
        height: contentColumn.implicitHeight + Theme.Theme.spacingLarge * 2

        color: Theme.Theme.panelBackground
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) nightlightPanel.visible = false;
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }

        Column {
            id: contentColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.Theme.spacingLarge
            spacing: Theme.Theme.spacingLarge


            Rectangle {
                width: parent.width
                height: 22
                color: "transparent"

                Text {
                    id: headerIcon
                    text: "󰖔"
                    color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeLarge
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "Night Light"
                    color: Theme.Theme.text
                    font.pixelSize: Theme.Theme.fontSizeSubtitle
                    font.bold: true
                    anchors.left: headerIcon.right
                    anchors.leftMargin: Theme.Theme.spacingMedium
                    anchors.verticalCenter: parent.verticalCenter
                }


                Rectangle {
                    width: 44
                    height: 22
                    radius: 11
                    color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.surfaceVariant
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: Services.NightlightService.active ? Theme.Theme.primaryText : Theme.Theme.textMuted
                        x: Services.NightlightService.active ? 24 : 2
                        anchors.verticalCenter: parent.verticalCenter

                        Behavior on x {
                            NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Services.NightlightService.toggle()
                    }
                }
            }


            Rectangle {
                width: parent.width
                height: 1
                color: Theme.Theme.border
                opacity: 0.3
            }


            Column {
                width: parent.width
                spacing: Theme.Theme.spacingSmall

                Rectangle {
                    width: parent.width
                    height: 20
                    color: "transparent"

                    Text {
                        text: "Screen Temperature"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: Services.NightlightService.active ? Services.NightlightService.currentTemperature + "K" : "Disabled"
                        color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        font.bold: true
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Item {
                    width: parent.width
                    height: 24


                    Rectangle {
                        id: sliderTrack
                        width: parent.width
                        height: 6
                        radius: 3
                        anchors.verticalCenter: parent.verticalCenter

                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#ff5e00" } // Extremely Warm (2000K)
                            GradientStop { position: 0.5; color: "#ffb076" } // Warm Evening (4500K)
                            GradientStop { position: 1.0; color: "#a4c9fe" } // Cool Daylight (8000K)
                        }
                    }


                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        color: Theme.Theme.text
                        border.color: Theme.Theme.background
                        border.width: 2
                        anchors.verticalCenter: parent.verticalCenter


                        x: {
                            var min = 2000;
                            var max = 8000;
                            var t = Services.NightlightService.currentTemperature;
                            var clamped = Math.max(min, Math.min(max, t));
                            var percent = (clamped - min) / (max - min);
                            return percent * (parent.width - width);
                        }

                        Behavior on x {
                            enabled: !sliderMouse.dragActive
                            NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                        }
                    }

                    MouseArea {
                        id: sliderMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        property bool dragActive: false

                        onPressed: (mouse) => {
                            dragActive = true;
                            updateTemperature(mouse);
                        }
                        onPositionChanged: (mouse) => {
                            if (dragActive) updateTemperature(mouse);
                        }
                        onReleased: dragActive = false;
                        onCanceled: dragActive = false;

                        function updateTemperature(mouse) {
                            var min = 2000;
                            var max = 8000;
                            var percent = Math.max(0, Math.min(1, mouse.x / width));
                            var temp = Math.round(min + percent * (max - min));

                            temp = Math.round(temp / 100) * 100;
                            Services.NightlightService.setTemperature(temp);
                        }
                    }
                }
            }

            Column {
                width: parent.width
                spacing: Theme.Theme.spacingSmall

                Rectangle {
                    width: parent.width
                    height: 20
                    color: "transparent"

                    Text {
                        text: "Screen Gamma"
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: Services.NightlightService.active ? Services.NightlightService.currentGamma + "%" : "Disabled"
                        color: Services.NightlightService.active ? Theme.Theme.accent : Theme.Theme.textMuted
                        font.pixelSize: Theme.Theme.fontSizeNormal
                        font.bold: true
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Item {
                    width: parent.width
                    height: 24

                    Rectangle {
                        id: gammaSliderTrack
                        width: parent.width
                        height: 6
                        radius: 3
                        color: Theme.Theme.surfaceVariant
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            height: parent.height
                            width: {
                                var min = 20;
                                var max = 150;
                                var g = Services.NightlightService.currentGamma;
                                var clamped = Math.max(min, Math.min(max, g));
                                var percent = (clamped - min) / (max - min);
                                return percent * parent.width;
                            }
                            color: Theme.Theme.accent
                            radius: 3
                        }
                    }

                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        color: Theme.Theme.text
                        border.color: Theme.Theme.background
                        border.width: 2
                        anchors.verticalCenter: parent.verticalCenter

                        x: {
                            var min = 20;
                            var max = 150;
                            var g = Services.NightlightService.currentGamma;
                            var clamped = Math.max(min, Math.min(max, g));
                            var percent = (clamped - min) / (max - min);
                            return percent * (parent.width - width);
                        }

                        Behavior on x {
                            enabled: !gammaSliderMouse.dragActive
                            NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                        }
                    }

                    MouseArea {
                        id: gammaSliderMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        property bool dragActive: false

                        onPressed: (mouse) => {
                            dragActive = true;
                            updateGamma(mouse);
                        }
                        onPositionChanged: (mouse) => {
                            if (dragActive) updateGamma(mouse);
                        }
                        onReleased: dragActive = false;
                        onCanceled: dragActive = false;

                        function updateGamma(mouse) {
                            var min = 20;
                            var max = 150;
                            var percent = Math.max(0, Math.min(1, mouse.x / width));
                            var gamma = Math.round(min + percent * (max - min));
                            Services.NightlightService.setGamma(gamma);
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.Theme.border
                opacity: 0.3
                visible: Services.NightlightService.profiles.length > 0
            }


            Column {
                width: parent.width
                spacing: Theme.Theme.spacingSmall
                visible: Services.NightlightService.profiles.length > 0

                Text {
                    text: "Profiles (from Config)"
                    color: Theme.Theme.textMuted
                    font.pixelSize: Theme.Theme.fontSizeSmall
                    font.bold: true
                }

                Repeater {
                    model: Services.NightlightService.profiles

                    delegate: Rectangle {
                        width: parent.width
                        height: 40
                        radius: Theme.Theme.radiusMedium
                        color: {
                            var isCurrent = Services.NightlightService.active && 
                                            !modelData.identity && 
                                            Math.abs(Services.NightlightService.currentTemperature - modelData.temperature) < 50;
                            var isCurrentIdentity = !Services.NightlightService.active && modelData.identity;
                            
                            if (isCurrent || isCurrentIdentity) {
                                return Theme.Theme.hover;
                            }
                            return profileMouse.containsMouse ? Theme.Theme.surfaceVariant : "transparent";
                        }
                        border.color: Theme.Theme.border
                        border.width: {
                            var isCurrent = Services.NightlightService.active && 
                                            !modelData.identity && 
                                            Math.abs(Services.NightlightService.currentTemperature - modelData.temperature) < 50;
                            var isCurrentIdentity = !Services.NightlightService.active && modelData.identity;
                            
                            return (isCurrent || isCurrentIdentity) ? 1 : 0;
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: "transparent"

                            Text {
                                id: profIcon
                                text: modelData.identity ? "󰖙" : "󰖔"
                                color: modelData.identity ? Theme.Theme.textMuted : Theme.Theme.accent
                                font.pixelSize: Theme.Theme.fontSizeLarge
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.Theme.spacingMedium
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Column {
                                anchors.left: profIcon.right
                                anchors.leftMargin: Theme.Theme.spacingMedium
                                anchors.verticalCenter: parent.verticalCenter
                                Text {
                                    text: modelData.name
                                    color: Theme.Theme.text
                                    font.pixelSize: Theme.Theme.fontSizeNormal
                                    font.bold: true
                                }
                                Text {
                                    text: modelData.time ? "@ " + modelData.time : ""
                                    color: Theme.Theme.textMuted
                                    font.pixelSize: Theme.Theme.fontSizeSmall
                                }
                            }

                            Text {
                                text: modelData.identity ? "Disabled" : modelData.temperature + "K"
                                color: Theme.Theme.textSecondary
                                font.pixelSize: Theme.Theme.fontSizeSmall
                                anchors.right: parent.right
                                anchors.rightMargin: Theme.Theme.spacingMedium
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: profileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Services.NightlightService.applyProfile(modelData);
                            }
                        }
                    }
                }
            }
        }
    }
}
