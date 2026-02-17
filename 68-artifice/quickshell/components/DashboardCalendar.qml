import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import ".." as Root

Rectangle {
    id: root
    Root.Theme { id: theme }

    width: theme.calendarWidth + theme.spacingLarge * 2
    height: calendarColumn.height + theme.spacingLarge * 2
    color: theme.surface
    radius: theme.radiusLarge
    border.color: theme.border
    border.width: theme.borderWidth
    
    Column {
        id: calendarColumn
        anchors.centerIn: parent
        width: theme.calendarWidth
        spacing: theme.spacingMedium
        
        // Calendar Header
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
            anchors.horizontalCenter: parent.horizontalCenter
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
            anchors.horizontalCenter: parent.horizontalCenter
            columns: 7
            spacing: theme.calendarGridSpacing
            
            Repeater {
                model: 42
                
                Rectangle {
                    property var dateInfo: {
                        var year = headerRow.currentDate.getFullYear();
                        var month = headerRow.currentDate.getMonth();
                        
                        var firstDay = new Date(year, month, 1);
                        var startDay = firstDay.getDay();
                        // Adjust for Monday start: 0 (Sun) becomes 6, 1 (Mon) becomes 0, etc.
                        startDay = (startDay + 6) % 7;
                        
                        var daysInMonth = new Date(year, month + 1, 0).getDate();
                        var daysInPrevMonth = new Date(year, month, 0).getDate();
                        
                        var day = index - startDay + 1;
                        
                        var displayDay = day;
                        var isCurrentMonth = true;
                        
                        if (day <= 0) {
                            displayDay = daysInPrevMonth + day;
                            isCurrentMonth = false;
                        } else if (day > daysInMonth) {
                            displayDay = day - daysInMonth;
                            isCurrentMonth = false;
                        }
                        
                        var today = new Date();
                        var isToday = isCurrentMonth && day === today.getDate() && 
                                month === today.getMonth() &&
                                year === today.getFullYear();
                        
                        return {
                            day: displayDay,
                            isCurrentMonth: isCurrentMonth,
                            isToday: isToday
                        };
                    }
                    
                    width: theme.calendarDayWidth
                    height: theme.calendarDayHeight
                    radius: theme.radiusSmall
                    
                    color: dateInfo.isToday ? theme.primary : 
                            (dayMouseArea.containsMouse && dateInfo.isCurrentMonth ? theme.hover : "transparent")
                    
                    Text {
                        anchors.centerIn: parent
                        text: dateInfo.day
                        color: dateInfo.isToday ? theme.primaryText : 
                                (dateInfo.isCurrentMonth ? theme.text : theme.textMuted)
                        font.pixelSize: theme.fontSizeNormal
                        font.bold: dateInfo.isToday
                    }
                    
                    MouseArea {
                        id: dayMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: dateInfo.isCurrentMonth
                    }
                }
            }
        }
    }
}
