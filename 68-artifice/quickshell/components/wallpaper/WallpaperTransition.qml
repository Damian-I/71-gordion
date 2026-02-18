import QtQuick
import Quickshell

Item {
    id: root
    
    required property string source

    property int duration: 500
    
    // Internal state
    property int activeIndex: 0
    property bool transitioning: false
    
    // Helper helpers
    property Item currentImg: (activeIndex === 0) ? img1 : img2
    property Item nextImg: (activeIndex === 0) ? img2 : img1
    
    onSourceChanged: {
        if (nextImg.source == "file://" + source) return;
        nextImg.source = source !== "" ? "file://" + source : "";
    }

    // Image 1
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
    
    // Image 2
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
        
        // If this is the "Next" image (the inactive one)
        if (img === nextImg && img.status === Image.Ready) {
             startTransition();
        }
    }
    
    function startTransition() {
        if (currentImg.source == "") {
             // First load
             root.activeIndex = (root.activeIndex === 0) ? 1 : 0;
             return;
        }
        
        root.transitioning = true;
        
        // Prepare Next Image
        nextImg.z = 10; // Ensure on top
        currentImg.z = 0;
        
        // Setup Fade
        nextImg.opacity = 0;
        nextImg.scale = 1;
        
        fadeAnim.start();
    }
    
    function finishTransition() {
        root.transitioning = false;
        
        // Swap active index so 'nextImg' becomes 'currentImg'
        root.activeIndex = (root.activeIndex === 0) ? 1 : 0;
        
        // Reset old image (now nextImg)
        nextImg.opacity = 1;
        nextImg.z = -1; // Push to back
        
        // Ensure new current is visible fully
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
    
    // Initial load handling
    Component.onCompleted: {
        // Force activeIndex 0 logic
        img1.z = 0; 
        img2.z = 1; // It will be "next"
    }
}
