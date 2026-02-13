import QtQuick

Rectangle {
    anchors.fill: parent
    color: "#1e1e2e"

    property int notificationCount: 0
    signal notificationBellClicked()

    // Left side
    Row {
        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 10
        
        Workspaces {}
    }
    
    // Center
    Row {
        anchors.centerIn: parent
        spacing: 10
        
        DateTime {
            id: dateTime
            onClicked: calendarPopup.visible = !calendarPopup.visible
        }
    }
    
    // Right side (for future widgets)
    Row {
        anchors {
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 10
        NotificationBell {
          count: notificationCount
          onClicked: notificationBellClicked()
        } 
        // Add widgets here later
    }
    
    // Calendar popup
    CalendarPopup {
        id: calendarPopup
    }
}
