import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    property bool active: true
    property int currentTemperature: 4500
    property int currentGamma: 100
    property list<var> profiles: []
    property string activeProfileName: ""

    property list<var> tempProfiles: []
    property var currentProfile: null
    property bool inProfile: false
    property string lastComment: ""

    Process {
        id: readConfigProcess
        command: ["cat", "/home/zemmy/.config/hypr/hyprsunset.conf"]
        onRunningChanged: {
            if (running) {
                service.tempProfiles = [];
                service.currentProfile = null;
                service.inProfile = false;
                service.lastComment = "";
            } else {
                service.profiles = service.tempProfiles;
            }
        }
        stdout: SplitParser {
            onRead: data => {
                service.parseLine(data);
            }
        }
    }

    function refresh() {
        readConfigProcess.running = true;
    }

    Component.onCompleted: {
        refresh();
    }

    function parseLine(data) {
        const lines = data.split('\n');
        for (let i = 0; i < lines.length; i++) {
            let line = lines[i].trim();
            if (!line) continue;

            if (line.startsWith("#")) {
                var comment = line.substring(1).trim();
                if (!service.inProfile) {
                    service.lastComment = comment;
                }
                continue;
            }

            if (line.startsWith("profile {")) {
                service.inProfile = true;
                service.currentProfile = {
                    "time": "",
                    "identity": false,
                    "temperature": 6000,
                    "gamma": 1.0,
                    "name": ""
                };
                if (service.lastComment) {
                    var lc = service.lastComment.toLowerCase();
                    if (lc.includes("morning")) service.currentProfile.name = "Morning";
                    else if (lc.includes("evening")) service.currentProfile.name = "Evening";
                    else if (lc.includes("late night") || lc.includes("night")) service.currentProfile.name = "Late Night";
                    else service.currentProfile.name = service.lastComment.split("(")[0].replace("Profile for", "").trim();
                }
                continue;
            }

            if (service.inProfile) {
                if (line.startsWith("}")) {
                    service.inProfile = false;
                    if (service.currentProfile) {
                        if (!service.currentProfile.name) {
                            service.currentProfile.name = "Profile " + (service.tempProfiles.length + 1);
                        }
                        var arr = service.tempProfiles;
                        arr.push(service.currentProfile);
                        service.tempProfiles = arr;
                        service.currentProfile = null;
                    }
                    service.lastComment = "";
                    continue;
                }

                var parts = line.split("#")[0].split("=");
                if (parts.length >= 2 && service.currentProfile) {
                    var key = parts[0].trim();
                    var val = parts[1].trim();

                    if (key === "time") {
                        service.currentProfile.time = val.replace(/['"]/g, "");
                    } else if (key === "identity") {
                        service.currentProfile.identity = (val === "true");
                    } else if (key === "temperature") {
                        service.currentProfile.temperature = parseInt(val);
                    } else if (key === "gamma") {
                        service.currentProfile.gamma = parseFloat(val);
                    }
                }
            }
        }
    }

    Process {
        id: setTempProcess
        command: ["hyprctl", "hyprsunset", "temperature", service.currentTemperature.toString()]
    }

    Process {
        id: setGammaProcess
        command: ["hyprctl", "hyprsunset", "gamma", service.currentGamma.toString()]
    }

    Process {
        id: setIdentityProcess
        command: ["hyprctl", "hyprsunset", "identity"]
    }

    function setTemperature(temp) {
        service.currentTemperature = temp;
        service.active = true;
        service.activeProfileName = "";
        setTempProcess.running = true;
    }

    function setGamma(gamma) {
        service.currentGamma = gamma;
        service.active = true;
        service.activeProfileName = "";
        setGammaProcess.running = true;
    }

    function setActive(isActive) {
        if (isActive === service.active) return;
        service.active = isActive;
        if (isActive) {
            setTempProcess.running = true;
            setGammaProcess.running = true;
        } else {
            setIdentityProcess.running = true;
            service.activeProfileName = "";
        }
    }

    function toggle() {
        setActive(!service.active);
    }

    function applyProfile(prof) {
        service.activeProfileName = prof.name;
        if (prof.identity) {
            service.active = false;
            setIdentityProcess.running = true;
        } else {
            service.currentTemperature = prof.temperature;
            if (prof.gamma !== undefined) {
                service.currentGamma = Math.round(prof.gamma * 100);
                setGammaProcess.running = true;
            }
            service.active = true;
            setTempProcess.running = true;
        }
    }
}

