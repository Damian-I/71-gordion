import QtQuick
import Quickshell
import Quickshell.Io

pragma Singleton

Item {
    id: service
    property list<var> bindings: []
    property string bindingsPath: "/home/zemmy/.config/hypr/bindings.lua"
    property string currentCategory: "General"
    property var tempBindings: []
    property string searchQuery: ""
    property var filteredBindings: {
        var q = searchQuery.toLowerCase();
        if (q === "") return bindings;
        var res = [];
        for (var i = 0; i < bindings.length; i++) {
            var b = bindings[i];
            if (b.action.toLowerCase().indexOf(q) !== -1 || b.keys.toLowerCase().indexOf(q) !== -1 || b.category.toLowerCase().indexOf(q) !== -1) {
                res.push(b);
            }
        }
        return res;
    }

    Process {
        id: readBindingsProcess
        command: ["cat", service.bindingsPath]
        
        onRunningChanged: {
            if (running) {
                // Starting to read
                service.tempBindings = [];
                service.currentCategory = "General";
            } else {
                // Finished reading
                service.bindings = service.tempBindings;
            }
        }
        
        stdout: SplitParser {
            onRead: data => {
                service.parseLine(data);
            }
        }
    }

    Component.onCompleted: {
        readBindingsProcess.running = true;
    }

    function refresh() {
        readBindingsProcess.running = true;
    }

    function parseLine(data) {
        const lines = data.split('\n');
        var temp = service.tempBindings;

        for (let i = 0; i < lines.length; i++) {
            let line = lines[i].trim();
            if (!line) continue;
            
            // Check for category comment
            if (line.startsWith("--") && !line.includes("hl.bind")) {
                const category = line.replace(/^--\s*/, "").trim();
                if (category && !category.includes("See https")) {
                    service.currentCategory = category;
                }
                continue;
            }

            // Check for hl.bind and --Desc
            if (line.includes("hl.bind")) {
                const descMatch = line.match(/--Desc:\s*(.*)$/);
                if (descMatch) {
                    const desc = descMatch[1].trim();
                    const inner = line.substring(line.indexOf("hl.bind(") + 8);
                    const commaIdx = inner.indexOf(",");
                    if (commaIdx !== -1) {
                        let keys = inner.substring(0, commaIdx).trim();
                        
                        // Basic substitution for common variables
                        keys = keys.replace(/mainMod/g, "SUPER")
                                   .replace(/appMod/g, "APPMOD")
                                   .replace(/["']/g, "")
                                   .replace(/\.\./g, "")
                                   .replace(/\+/g, " + ")
                                   .replace(/\s+/g, " ").trim();

                        var newBind = {
                            category: service.currentCategory,
                            keys: keys,
                            action: desc // Use description instead of code command
                        };
                        
                        temp.push(newBind);
                    }
                }
            }
        }
        service.tempBindings = temp;
    }
}
