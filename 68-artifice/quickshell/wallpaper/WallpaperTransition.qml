import QtQuick
import QtQuick.Effects
import Quickshell
import qs.services as Services
import qs.theme as Theme

Item {
    id: root

    required property string source

    property int duration: 800

    property int activeIndex: 0
    property bool transitioning: false

    property string transitionType: Services.WallpaperService.activeTransitionType

    property Item currentImg: (activeIndex === 0) ? img1 : img2
    property Item nextImg: (activeIndex === 0) ? img2 : img1

    property Item currentImgEffect: (activeIndex === 0) ? img1Effect : img2Effect
    property Item nextImgEffect: (activeIndex === 0) ? img2Effect : img1Effect

    onSourceChanged: {
        if (nextImg.source == "file://" + source) return;
        nextImg.source = source !== "" ? "file://" + source : "";
    }

    // Mask source container (used for circle reveal)
    Item {
        id: maskSourceItem
        width: root.width
        height: root.height
        visible: false
        layer.enabled: true

        Rectangle {
            id: maskCircle
            width: 0
            height: width
            radius: width / 2
            color: Theme.Theme.background
            anchors.centerIn: parent
        }
    }

    // Image 1 Wrapper
    Item {
        id: img1Container
        anchors.fill: parent
        z: root.activeIndex === 0 ? 0 : -1

        Image {
            id: img1
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            visible: !img1Effect.visible
            sourceSize.width: Math.max(3840, root.width)
            sourceSize.height: Math.max(2160, root.height)

            onStatusChanged: checkTransition(img1)
        }

        MultiEffect {
            id: img1Effect
            anchors.fill: img1
            source: img1
            maskEnabled: false
            maskSource: maskSourceItem
            visible: maskEnabled
        }
    }

    // Image 2 Wrapper
    Item {
        id: img2Container
        anchors.fill: parent
        z: root.activeIndex === 1 ? 0 : -1

        Image {
            id: img2
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            visible: !img2Effect.visible
            sourceSize.width: Math.max(3840, root.width)
            sourceSize.height: Math.max(2160, root.height)

            onStatusChanged: checkTransition(img2)
        }

        MultiEffect {
            id: img2Effect
            anchors.fill: img2
            source: img2
            maskEnabled: false
            maskSource: maskSourceItem
            visible: maskEnabled
        }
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
        
        var type = root.transitionType;
        
        // Setup z-order: next image is on top
        img1Container.z = (root.activeIndex === 0) ? -1 : 10;
        img2Container.z = (root.activeIndex === 1) ? -1 : 10;
        
        // Reset default states
        nextImg.opacity = 1;
        
        img1Effect.maskEnabled = false;
        img2Effect.maskEnabled = false;
        
        if (type === "fade") {
            nextImg.opacity = 0;
            fadeAnim.start();
        } else if (type === "circle-reveal") {
            nextImgEffect.maskEnabled = true;
            maskCircle.width = 0;
            
            circleRevealAnim.start();
        } else {
            nextImg.opacity = 0;
            fadeAnim.start();
        }
    }

    function finishTransition() {
        root.transitioning = false;
        root.activeIndex = (root.activeIndex === 0) ? 1 : 0;
        
        img1Container.z = (root.activeIndex === 0) ? 0 : -1;
        img2Container.z = (root.activeIndex === 1) ? 0 : -1;
        
        img1.opacity = 1;
        img2.opacity = 1;
        
        img1Effect.maskEnabled = false;
        img2Effect.maskEnabled = false;
        maskCircle.width = 0;
    }

    // ──── Animations ────
    NumberAnimation {
        id: fadeAnim
        target: root.nextImg
        property: "opacity"
        from: 0
        to: 1
        duration: root.duration
        easing.type: Easing.InOutQuad
        onFinished: root.finishTransition()
    }

    NumberAnimation {
        id: circleRevealAnim
        target: maskCircle
        property: "width"
        from: 0
        to: Math.max(root.width, root.height) * 1.5
        duration: root.duration
        easing.type: Easing.OutCubic
        onFinished: root.finishTransition()
    }

    Component.onCompleted: {
        img1Container.z = 0;
        img2Container.z = -1;
    }
}
