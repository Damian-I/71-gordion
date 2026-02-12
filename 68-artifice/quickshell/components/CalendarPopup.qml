import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: calendarPopup
    
    visible: false
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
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
        onClicked: calendarPopup.visible = false
    }
    
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            calendarPopup.visible = false;
        }
    }
    
    // Calendar positioned at top center
    Rectangle {
        id: calendarRect
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5  // Just below the bar
        
        width: 300
        height: 340
        
        color: "#1e1e2e"
        radius: 8
        border.color: "#313244"
        border.width: 1
        
        // Prevent clicks from closing
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }
        
        Column {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 10
            
            Row {
                id: headerRow
                width: parent.width
                height: 30
                
                property date currentDate: new Date()
                
                Rectangle {
                    width: 30
                    height: 30
                    radius: 4
                    color: prevMouseArea.containsMouse ? "#313244" : "transparent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: "#cdd6f4"
                        font.pixelSize: 20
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
                    width: parent.width - 60
                    height: 30
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    
                    color: "#cdd6f4"
                    font.pixelSize: 16
                    font.bold: true
                    
                    text: {
                        var months = ["January", "February", "March", "April", "May", "June",
                                     "July", "August", "September", "October", "November", "December"];
                        return months[headerRow.currentDate.getMonth()] + " " + headerRow.currentDate.getFullYear();
                    }
                }
                
                Rectangle {
                    width: 30
                    height: 30
                    radius: 4
                    color: nextMouseArea.containsMouse ? "#313244" : "transparent"
                    
                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: "#cdd6f4"
                        font.pixelSize: 20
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
                        width: 38
                        height: 25
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        
                        text: modelData
                        color: "#6c7086"
                        font.pixelSize: 10
                    }
                }
            }
            
            Grid {
                id: calendarGrid
                width: parent.width
                columns: 7
                spacing: 2
                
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
                        
                        width: 38
                        height: 38
                        radius: 4
                        
                        color: dateInfo.isToday ? "#89b4fa" : 
                               (dayMouseArea.containsMouse && dateInfo.valid ? "#313244" : "transparent")
                        
                        Text {
                            anchors.centerIn: parent
                            text: dateInfo.valid ? dateInfo.day : ""
                            color: dateInfo.isToday ? "#1e1e2e" : 
                                   (dateInfo.valid ? "#cdd6f4" : "#6c7086")
                            font.pixelSize: 12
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
