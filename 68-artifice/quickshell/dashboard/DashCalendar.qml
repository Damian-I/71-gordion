import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.theme as Theme

Item {
    id: root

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
        if (currentMonth === 0) { currentMonth = 11; currentYear--; }
        else currentMonth--;
    }

    function nextMonth() {
        if (currentMonth === 11) { currentMonth = 0; currentYear++; }
        else currentMonth++;
    }

    property int firstDayIndex: getFirstDayOfMonth(currentMonth, currentYear)
    property int daysInMonth: getDaysInMonth(currentMonth, currentYear)
    property int requiredRows: Math.ceil((firstDayIndex + daysInMonth) / 7)
    property int totalCells: requiredRows * 7

    property int gridHeight: requiredRows * Theme.Theme.calendarGridHeight + (requiredRows - 1) * Theme.Theme.calendarGridSpacing

    property int effectiveContentHeight:
        (Theme.Theme.spacingMedium * 2) +
        (Theme.Theme.spacingMedium * 2) +
        Theme.Theme.headerHeight +
        Theme.Theme.calendarHeaderHeight +
        gridHeight

    width: Theme.Theme.calendarWidth + (Theme.Theme.spacingMedium * 2)
    height: effectiveContentHeight

    Rectangle {
        anchors.fill: parent
        color: Theme.Theme.surface
        radius: Theme.Theme.radiusLarge
        border.color: Theme.Theme.border
        border.width: Theme.Theme.borderWidth

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.Theme.spacingMedium
            spacing: Theme.Theme.spacingMedium

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.Theme.headerHeight

                Button {
                    text: "←"
                    flat: true
                    onClicked: prevMonth()
                    background: Rectangle {
                        color: parent.down ? Theme.Theme.surfaceVariant : "transparent"
                        radius: Theme.Theme.radiusSmall
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: getMonthName(currentMonth) + " " + currentYear
                    color: Theme.Theme.text
                    font.bold: true
                    font.pixelSize: Theme.Theme.fontSizeLarge
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Button {
                    text: "→"
                    flat: true
                    onClicked: nextMonth()
                    background: Rectangle {
                        color: parent.down ? Theme.Theme.surfaceVariant : "transparent"
                        radius: Theme.Theme.radiusSmall
                    }
                    contentItem: Text {
                        text: parent.text
                        color: Theme.Theme.text
                        font.pixelSize: Theme.Theme.fontSizeLarge
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.Theme.calendarGridSpacing

                Repeater {
                    model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Theme.Theme.calendarHeaderHeight

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: Theme.Theme.textMuted
                            font.pixelSize: Theme.Theme.fontSizeSmall
                        }
                    }
                }
            }

            GridLayout {
                id: calendarGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                columnSpacing: Theme.Theme.calendarGridSpacing
                rowSpacing: Theme.Theme.calendarGridSpacing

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
                            if (isCurrentMonth) return index - root.firstDayIndex + 1;
                            else if (isPrevMonth) return daysInPrevMonth - (root.firstDayIndex - index - 1);
                            else return index - (root.firstDayIndex + root.daysInMonth) + 1;
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width, parent.height)
                            height: width
                            radius: Theme.Theme.radiusSmall
                            color: isCurrentMonth && isToday(displayDay, true) ? Theme.Theme.primary : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: displayDay
                                color: {
                                    if (!isCurrentMonth) return Theme.Theme.textMuted;
                                    if (isToday(displayDay, true)) return Theme.Theme.primaryText;
                                    return Theme.Theme.text;
                                }
                                opacity: isCurrentMonth ? 1.0 : 0.5
                                font.bold: isCurrentMonth && isToday(displayDay, true)
                            }

                            MouseArea {
                                anchors.fill: parent
                                enabled: isCurrentMonth
                                hoverEnabled: true
                                onEntered: {
                                    if (isCurrentMonth && !isToday(displayDay, true)) parent.color = Theme.Theme.surfaceVariant
                                }
                                onExited: {
                                    if (isCurrentMonth && !isToday(displayDay, true)) parent.color = "transparent"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
