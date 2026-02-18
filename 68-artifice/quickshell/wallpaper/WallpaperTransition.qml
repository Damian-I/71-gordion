import QtQuick
import Quickshell

Item {
    id: root

    required property string source

    property int duration: 500

    property int activeIndex: 0
    property bool transitioning: false

    property Item currentImg: (activeIndex === 0) ? img1 : img2
    property Item nextImg: (activeIndex === 0) ? img2 : img1

    onSourceChanged: {
        if (nextImg.source == "file://" + source) return;
        nextImg.source = source !== "" ? "file://" + source : "";
    }

    Image {
        id: img1
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        z: root.activeIndex === 0 ? 0 : (root.transitioning ? 1 : -1)
        visible: true

        onStatusChanged: checkTransition(img1)
    }

    Image {
        id: img2
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        z: root.activeIndex === 1 ? 0 : (root.transitioning ? 1 : -1)
        visible: true

        onStatusChanged: checkTransition(img2)
    }

    function checkTransition(img) {
        if (root.transitioning) return;
        if (img.source == "") return;
        if (img === nextImg && img.status === Image.Ready) {
            startTransition();
        }
    }

    function startTransition() {
        if (currentImg.source == "") {
            root.activeIndex = (root.activeIndex === 0) ? 1 : 0;
            return;
        }

        root.transitioning = true;
        nextImg.z = 10;
        currentImg.z = 0;
        nextImg.opacity = 0;
        nextImg.scale = 1;
        fadeAnim.start();
    }

    function finishTransition() {
        root.transitioning = false;
        root.activeIndex = (root.activeIndex === 0) ? 1 : 0;
        nextImg.opacity = 1;
        nextImg.z = -1;
        currentImg.opacity = 1;
        currentImg.z = 0;
    }

    NumberAnimation {
        id: fadeAnim
        target: root.nextImg
        property: "opacity"
        from: 0
        to: 1
        duration: root.duration
        easing.type: Easing.OutQuad
        onFinished: root.finishTransition()
    }

    Component.onCompleted: {
        img1.z = 0;
        img2.z = 1;
    }
}
