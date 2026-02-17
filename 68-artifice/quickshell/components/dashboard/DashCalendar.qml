import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../" as Root

Item {
    id: root

    Root.Theme { id: theme }

    property var currentDate: new Date()
    property int currentMonth: currentDate.getMonth()
    property int currentYear: currentDate.getFullYear()
    
    function getDaysInMonth(month, year) {
        return new Date(year, month + 1, 0).getDate();
    }
    
    function getDaysInPrevMonth(month, year) {
        return new Date(year, month, 0).getDate();
    }

    function getFirstDayOfMonth(month, year) {
        // 0 = Monday, 6 = Sunday
        let day = new Date(year, month, 1).getDay();
        return (day + 6) % 7;
    }
    
    function getMonthName(month) {
        const date = new Date(2000, month, 1);
        return date.toLocaleString(Qt.locale(), "MMMM");
    }
    
    function isToday(day, isCurrentMonth) {
        if (!isCurrentMonth) return false;
        const today = new Date();
        return day === today.getDate() && 
               currentMonth === today.getMonth() && 
               currentYear === today.getFullYear();
    }
    
    function prevMonth() {
        if (currentMonth === 0) {
            currentMonth = 11;
            currentYear--;
        } else {
            currentMonth--;
        }
    }
    
    function nextMonth() {
        if (currentMonth === 11) {
            currentMonth = 0;
            currentYear++;
        } else {
            currentMonth++;
        }
    }

    // Dynamic row calculation
    property int firstDayIndex: getFirstDayOfMonth(currentMonth, currentYear)
    property int daysInMonth: getDaysInMonth(currentMonth, currentYear)
    property int requiredRows: Math.ceil((firstDayIndex + daysInMonth) / 7)
    property int totalCells: requiredRows * 7

    // Dynamic height based on rows
    // Grid height = rows * cellHeight + (rows-1) * spacing
    property int gridHeight: requiredRows * theme.calendarGridHeight + (requiredRows - 1) * theme.calendarGridSpacing
    
    // Total layout height: padding*2 + spacing*2 (between elements) + header + dayHeader + grid
    property int effectiveContentHeight: 
        (theme.spacingMedium * 2) + 
        (theme.spacingMedium * 2) + 
        theme.headerHeight + 
        theme.calendarHeaderHeight + 
        gridHeight

    width: theme.calendarWidth + (theme.spacingMedium * 2)
    height: effectiveContentHeight

    Rectangle {
        anchors.fill: parent
        color: theme.surface
        radius: theme.radiusLarge
        border.color: theme.border
        border.width: theme.borderWidth

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: theme.spacingMedium
            spacing: theme.spacingMedium

            // Header
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: theme.headerHeight
                
                Button {
                    text: "←"
                    flat: true
                    onClicked: prevMonth()
                    background: Rectangle {
                        color: parent.down ? theme.surfaceVariant : "transparent"
                        radius: theme.radiusSmall
                    }
                    contentItem: Text {
                        text: parent.text
                        color: theme.text
                        font.pixelSize: theme.fontSizeLarge
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                
                Text {
                    Layout.fillWidth: true
                    text: getMonthName(currentMonth) + " " + currentYear
                    color: theme.text
                    font.bold: true
                    font.pixelSize: theme.fontSizeLarge
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                
                Button {
                    text: "→"
                    flat: true
                    onClicked: nextMonth()
                    background: Rectangle {
                        color: parent.down ? theme.surfaceVariant : "transparent"
                        radius: theme.radiusSmall
                    }
                    contentItem: Text {
                        text: parent.text
                        color: theme.text
                        font.pixelSize: theme.fontSizeLarge
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // Days of Week
            RowLayout {
                Layout.fillWidth: true
                spacing: theme.calendarGridSpacing
                
                Repeater {
                    model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                    
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: theme.calendarHeaderHeight
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: theme.textMuted
                            font.pixelSize: theme.fontSizeSmall
                        }
                    }
                }
            }

            // Calendar Grid
            GridLayout {
                id: calendarGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                columnSpacing: theme.calendarGridSpacing
                rowSpacing: theme.calendarGridSpacing
                
                Repeater {
                    model: root.totalCells
                    
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        
                        property int daysInPrevMonth: getDaysInPrevMonth(currentMonth, currentYear)
                        
                        property bool isCurrentMonth: index >= root.firstDayIndex && index < root.firstDayIndex + root.daysInMonth
                        property bool isPrevMonth: index < root.firstDayIndex
                        property bool isNextMonth: index >= root.firstDayIndex + root.daysInMonth
                        
                        property int displayDay: {
                            if (isCurrentMonth) {
                                return index - root.firstDayIndex + 1;
                            } else if (isPrevMonth) {
                                return daysInPrevMonth - (root.firstDayIndex - index - 1);
                            } else {
                                return index - (root.firstDayIndex + root.daysInMonth) + 1;
                            }
                        }
                        
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height)
                            height: width
                            radius: theme.radiusSmall
                            
                            color: isCurrentMonth && isToday(displayDay, true) ? theme.primary : "transparent"
                            border.color: isCurrentMonth && isToday(displayDay, true) ? "transparent" : "transparent"
                            
                            Text {
                                anchors.centerIn: parent
                                text: displayDay
                                color: {
                                    if (!isCurrentMonth) return theme.textMuted;
                                    if (isToday(displayDay, true)) return theme.primaryText;
                                    return theme.text;
                                }
                                opacity: isCurrentMonth ? 1.0 : 0.5
                                font.bold: isCurrentMonth && isToday(displayDay, true)
                            }
                            
                            MouseArea {
                                anchors.fill: parent
                                enabled: isCurrentMonth
                                hoverEnabled: true
                                onEntered: {
                                    if (isCurrentMonth && !isToday(displayDay, true)) {
                                        parent.color = theme.surfaceVariant
                                    }
                                }
                                onExited: {
                                    if (isCurrentMonth && !isToday(displayDay, true)) {
                                        parent.color = "transparent"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
