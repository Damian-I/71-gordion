/**
 * Window enumeration for Hyprland window-snap.
 * Parses hyprctl monitors + clients JSON into global window rects.
 */
function parseHyprland(monitorsJson, clientsJson) {
    var rects = [];
    try {
        var activeWs = [];
        var monitors = JSON.parse(monitorsJson);
        for (var m = 0; m < monitors.length; m++) {
            if (monitors[m].activeWorkspace) activeWs.push(monitors[m].activeWorkspace.id);
        }
        var clients = JSON.parse(clientsJson);
        for (var i = 0; i < clients.length; i++) {
            var c = clients[i];
            if (!c.mapped || c.hidden) continue;
            if (!c.workspace || activeWs.indexOf(c.workspace.id) === -1) continue;
            if (!c.size || c.size[0] <= 0 || c.size[1] <= 0) continue;
            if (!c.at) continue;
            rects.push({ x: c.at[0], y: c.at[1], w: c.size[0], h: c.size[1], z: c.focusHistoryID });
        }
    } catch (e) {
        return [];
    }
    return rects;
}
