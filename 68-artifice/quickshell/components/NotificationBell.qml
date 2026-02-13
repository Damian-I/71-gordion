import QtQuick

Rectangle {
    id: bell
    width: 30
    height: 24
    color: mouseArea.containsMouse ? "#313244" : "transparent"
    radius: 4
    
    property int count: 0
    signal clicked()
    
    Text {
        anchors.centerIn: parent
        text: "󰂚"
        color: "#C8D0ED"
        font.pixelSize: 16
    }
    
    Rectangle {
        visible: bell.count > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 2
        
        width: 16
        height: 16
        radius: 8
        color: "#f38ba8"
        
        Text {
            anchors.centerIn: parent
            text: bell.count > 9 ? "9+" : bell.count
            color: "#1e1e2e"
            font.pixelSize: 8
            font.bold: true
        }
    }
    
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: bell.clicked()
    }
}
