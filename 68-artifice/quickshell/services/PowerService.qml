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

    // ──── Public API ────
    function lock() { lockProcess.running = true; }
    function sleep() { sleepProcess.running = true; }
    function hibernate() { hibernateProcess.running = true; }
    function logout() { logoutProcess.running = true; }
    function reboot() { rebootProcess.running = true; }
    function shutdown() { shutdownProcess.running = true; }
}
