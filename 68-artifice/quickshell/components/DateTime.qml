import QtQuick
import ".." as Root

Text {
    Root.Theme { id: theme }
    
    id: root
    
    color: theme.text
    font.pixelSize: theme.fontSizeNormal
    signal clicked(var mouse)
    
    // ... existing functions ...
    // Note: I will replace the signal line and MouseArea block
    
    function updateTime() {
        var now = new Date();
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        var dayName = days[now.getDay()];
        var day = now.getDate();
        var hours = now.getHours();
        var minutes = now.getMinutes();
        var timeStr = (hours < 10 ? "0" : "") + hours + ":" + (minutes < 10 ? "0" : "") + minutes;
        root.text = timeStr + " • " + dayName + " " + day;
    }
    
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.updateTime()
    }
    
    Component.onCompleted: root.updateTime()
    
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => root.clicked(mouse)
        cursorShape: Qt.PointingHandCursor
    }
}
