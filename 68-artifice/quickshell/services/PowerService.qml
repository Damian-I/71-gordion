import QtQuick
import Quickshell.Io

pragma Singleton

Item {
    id: service
    visible: false

    // ──── System Command Processes ────
    Process {
        id: lockProcess
        command: ["loginctl", "lock-session"]
    }

    Process {
        id: sleepProcess
        command: ["systemctl", "suspend"]
    }

    Process {
        id: hibernateProcess
        command: ["systemctl", "hibernate"]
    }

    Process {
        id: logoutProcess
        command: ["hyprctl", "dispatch", "exit"]
    }

    Process {
        id: rebootProcess
        command: ["systemctl", "reboot"]
    }

    Process {
        id: shutdownProcess
        command: ["systemctl", "poweroff"]
    }

    // ──── Timer State ────
    property bool isTimerActive: false
    property string scheduledActionName: ""
    property int remainingMinutes: 0

    property string formattedRemainingTime: {
        if (remainingMinutes <= 0) return "0m";
        let days = Math.floor(remainingMinutes / 1440);
        let hours = Math.floor((remainingMinutes % 1440) / 60);
        let mins = remainingMinutes % 60;
        
        let parts = [];
        if (days > 0) parts.push(days + "d");
        if (hours > 0) parts.push(hours + "h");
        if (mins > 0 || parts.length === 0) parts.push(mins + "m");
        
        return parts.join(" ");
    }

    Timer {
        id: eventTimer
        interval: 60000 // 1 minute
        repeat: true
        onTriggered: {
            service.remainingMinutes--
            if (service.remainingMinutes <= 0) {
                stop()
                service.isTimerActive = false
                
                if (service.scheduledActionName === "Shutdown") {
                    service.shutdown()
                } else if (service.scheduledActionName === "Sleep") {
                    service.sleep()
                } else if (service.scheduledActionName === "Restart") {
                    service.reboot()
                } else if (service.scheduledActionName === "Lock") {
                    service.lock()
                } else if (service.scheduledActionName === "Hibernate") {
                    service.hibernate()
                } else if (service.scheduledActionName === "Log Out") {
                    service.logout()
                }
                
                service.scheduledActionName = ""
            }
        }
    }

    // ──── Public API ────
    function lock() { lockProcess.running = true; }
    function sleep() { sleepProcess.running = true; }
    function hibernate() { hibernateProcess.running = true; }
    function logout() { logoutProcess.running = true; }
    function reboot() { rebootProcess.running = true; }
    function shutdown() { shutdownProcess.running = true; }

    function scheduleEvent(name, minutes) {
        service.scheduledActionName = name;
        service.remainingMinutes = minutes;
        service.isTimerActive = true;
        eventTimer.start();
    }

    function parseTimeString(timeStr) {
        timeStr = timeStr.trim().toLowerCase();
        if (!timeStr) return 0;

        // Literal time HH:MM
        var literalMatch = timeStr.match(/^(\d{1,2}):(\d{2})$/);
        if (literalMatch) {
            var targetHours = parseInt(literalMatch[1], 10);
            var targetMinutes = parseInt(literalMatch[2], 10);
            var now = new Date();
            var target = new Date(now.getTime());
            target.setHours(targetHours, targetMinutes, 0, 0);
            
            if (target <= now) {
                target.setDate(target.getDate() + 1);
            }
            return Math.round((target - now) / 60000);
        }

        // Durations or plain number
        var total = 0;
        var dMatch = timeStr.match(/(\d+)d/);
        if (dMatch) total += parseInt(dMatch[1], 10) * 24 * 60;
        
        var hMatch = timeStr.match(/(\d+)h/);
        if (hMatch) total += parseInt(hMatch[1], 10) * 60;
        
        var mMatch = timeStr.match(/(\d+)m/);
        if (mMatch) total += parseInt(mMatch[1], 10);
        
        if (total === 0 && /^\d+$/.test(timeStr)) {
            total = parseInt(timeStr, 10);
        }
        
        return total;
    }

    function scheduleCustomEvent(name, timeStr) {
        var minutes = parseTimeString(timeStr);
        if (minutes > 0) {
            scheduleEvent(name, minutes);
            return true;
        }
        return false;
    }

    function cancelScheduledEvent() {
        eventTimer.stop();
        service.isTimerActive = false;
        service.scheduledActionName = "";
        service.remainingMinutes = 0;
    }
}
