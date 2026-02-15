import QtQuick
import Quickshell
import Quickshell.Wayland
import ".." as Root

PanelWindow {
    Root.Theme { id: theme }

    id: calendarPopup
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "quickshell-calendar"
    
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    
    color: "transparent"
    
    // Close on click outside or escape
    MouseArea {
        anchors.fill: parent
        onPressed: calendarPopup.visible = false
    }
    
    // Calendar positioned at top center
    Rectangle {
        id: calendarRect
        anchors.horizontalCenter: parent.horizontalCenter
        y: theme.spacingSmall
        
        width: theme.calendarWidth
        height: theme.calendarHeight
        
        color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.95)
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth
        
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                calendarPopup.visible = false;
            }
        }
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: theme.spacingLarge
            spacing: theme.spacingMedium
            
            Row {
                id: headerRow
                width: parent.width
                height: theme.calendarHeaderHeight

                property date currentDate: new Date()
                
                Rectangle {
                    width: theme.calendarHeaderWidth
                    height: theme.calendarHeaderHeight
                    radius: theme.radiusSmall
                    color: prevMouseArea.containsMouse ? theme.hover : "transparent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: theme.text
                        font.pixelSize: theme.fontSizeLarge
                    }
                    
                    MouseArea {
                        id: prevMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            var newDate = new Date(headerRow.currentDate);
                            newDate.setMonth(newDate.getMonth() - 1);
                            headerRow.currentDate = newDate;
                        }
                    }
                }
                
                Text {
                    width: parent.width - theme.calendarHeaderHeight * 2
                    height: theme.calendarHeaderHeight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    
                    color: theme.text
                    font.pixelSize: theme.fontSizeLarge
                    font.bold: true
                    
                    text: {
                        var months = ["January", "February", "March", "April", "May", "June",
                                     "July", "August", "September", "October", "November", "December"];
                        return months[headerRow.currentDate.getMonth()] + " " + headerRow.currentDate.getFullYear();
                    }
                }
                
                Rectangle {
                    width: theme.calendarHeaderWidth
                    height: theme.calendarHeaderHeight
                    radius: theme.radiusSmall
                    color: nextMouseArea.containsMouse ? theme.hover : "transparent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: theme.text
                        font.pixelSize: theme.fontSizeLarge
                    }
                    
                    MouseArea {
                        id: nextMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            var newDate = new Date(headerRow.currentDate);
                            newDate.setMonth(newDate.getMonth() + 1);
                            headerRow.currentDate = newDate;
                        }
                    }
                }
            }
            
            Grid {
                width: parent.width
                columns: 7
                spacing: 2
                
                Repeater {
                    model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                    
                    Text {
                        width: theme.calendarDayWidth
                        height: theme.calendarDayHeight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        
                        text: modelData
                        color: theme.textMuted
                        font.pixelSize: theme.fontSizeSmall
                    }
                }
            }
            
            Grid {
                id: calendarGrid
                width: parent.width
                columns: 7
                spacing: theme.calendarGridSpacing
                
                Repeater {
                    model: 42
                    
                    Rectangle {
                        property var dateInfo: {
                            var firstDay = new Date(headerRow.currentDate.getFullYear(), 
                                                   headerRow.currentDate.getMonth(), 1);
                            var startDay = firstDay.getDay();
                            // Adjust for Monday start: 0 (Sun) becomes 6, 1 (Mon) becomes 0, etc.
                            startDay = (startDay + 6) % 7;
                            var day = index - startDay + 1;
                            var daysInMonth = new Date(headerRow.currentDate.getFullYear(), 
                                                       headerRow.currentDate.getMonth() + 1, 0).getDate();
                            var today = new Date();
                            
                            return {
                                day: day,
                                valid: day > 0 && day <= daysInMonth,
                                isToday: day === today.getDate() && 
                                        headerRow.currentDate.getMonth() === today.getMonth() &&
                                        headerRow.currentDate.getFullYear() === today.getFullYear()
                            };
                        }
                        
                        width: theme.calendarDayWidth
                        height: theme.calendarDayHeight
                        radius: theme.radiusSmall
                        
                        color: dateInfo.isToday ? theme.primary : 
                               (dayMouseArea.containsMouse && dateInfo.valid ? theme.hover : "transparent")
                        
                        Text {
                            anchors.centerIn: parent
                            text: dateInfo.valid ? dateInfo.day : ""
                            color: dateInfo.isToday ? theme.primaryText : 
                                   (dateInfo.valid ? theme.text : theme.textMuted)
                            font.pixelSize: theme.fontSizeNormal
                            font.bold: dateInfo.isToday
                        }
                        
                        MouseArea {
                            id: dayMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: dateInfo.valid
                        }
                    }
                }
            }
        }
    }
}
