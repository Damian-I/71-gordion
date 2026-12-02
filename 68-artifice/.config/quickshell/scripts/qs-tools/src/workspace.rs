use serde_json::Value;
use std::process::Command;

const FIRST_DYNAMIC: i64 = 11;

fn hyprctl_json(what: &str) -> Vec<Value> {
    Command::new("hyprctl")
        .args([what, "-j"])
        .output()
        .ok()
        .and_then(|o| serde_json::from_slice(&o.stdout).ok())
        .unwrap_or_default()
}

fn eval(code: &str) {
    let _ = Command::new("hyprctl").args(["eval", code]).status();
}

fn notify(message: &str) {
    let _ = Command::new("notify-send")
        .args(["-a", "qs-workspace", "Workspaces", message])
        .status();
}

fn focus(id: i64) {
    eval(&format!("hl.dispatch(hl.dsp.focus({{ workspace = '{id}' }}))"));
}

pub fn add() {
    let monitors = hyprctl_json("monitors");
    let Some(monitor) = monitors.iter().find(|m| m["focused"].as_bool() == Some(true)) else {
        return;
    };
    let name = monitor["name"].as_str().unwrap_or_default();

    let used: Vec<i64> = hyprctl_json("workspaces")
        .iter()
        .filter_map(|w| w["id"].as_i64())
        .collect();
    let mut id = FIRST_DYNAMIC;
    while used.contains(&id) {
        id += 1;
    }

    eval(&format!(
        "hl.workspace_rule({{ workspace = '{id}', monitor = '{name}' }})"
    ));
    focus(id);
}

pub fn remove() {
    let monitors = hyprctl_json("monitors");
    let Some(monitor) = monitors.iter().find(|m| m["focused"].as_bool() == Some(true)) else {
        return;
    };
    let name = monitor["name"].as_str().unwrap_or_default();
    let current = monitor["activeWorkspace"]["id"].as_i64().unwrap_or(0);

    if current < FIRST_DYNAMIC {
        notify("Only workspaces created with Super + = can be removed");
        return;
    }

    let on_monitor = hyprctl_json("workspaces")
        .iter()
        .filter(|w| w["monitor"].as_str() == Some(name))
        .filter_map(|w| w["id"].as_i64())
        .collect::<Vec<_>>();
    let ruled = hyprctl_json("workspacerules")
        .iter()
        .filter(|r| r["monitor"].as_str() == Some(name))
        .filter_map(|r| r["workspaceString"].as_str()?.parse::<i64>().ok())
        .filter(|id| *id < FIRST_DYNAMIC)
        .collect::<Vec<_>>();

    let Some(target) = on_monitor
        .into_iter()
        .chain(ruled)
        .filter(|id| *id > 0 && *id < current)
        .max()
    else {
        notify("No workspace on this monitor to fall back to");
        return;
    };

    for client in hyprctl_json("clients") {
        if client["workspace"]["id"].as_i64() != Some(current) {
            continue;
        }
        if let Some(address) = client["address"].as_str() {
            eval(&format!(
                "hl.dispatch(hl.dsp.window.move({{ workspace = '{target}', follow = false, window = 'address:{address}' }}))"
            ));
        }
    }
    focus(target);
}
