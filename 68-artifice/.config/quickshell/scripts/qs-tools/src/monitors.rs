use serde::{Deserialize, Serialize};
use std::fs;
use std::process::Command;
use std::path::PathBuf;

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct MonitorConfig {
    pub output: String,
    pub mode: String,
    pub position: String,
    pub scale: f64,
    #[serde(default)]
    pub transform: i32,
}

#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ActiveWorkspace {
    pub id: i32,
    pub name: String,
}

#[derive(Serialize, Deserialize, Debug, Clone)]
#[serde(rename_all = "camelCase")]
pub struct HyprctlMonitor {
    pub id: i32,
    pub name: String,
    pub description: String,
    pub make: String,
    pub model: String,
    pub serial: String,
    pub width: i32,
    pub height: i32,
    pub refresh_rate: f64,
    pub x: i32,
    pub y: i32,
    pub active_workspace: ActiveWorkspace,
    pub scale: f64,
    pub transform: i32,
    pub focused: bool,
    pub disabled: bool,
    pub available_modes: Vec<String>,
}

#[derive(Serialize, Debug, Clone)]
pub struct MonitorInfo {
    pub output: String,
    pub mode: String,
    pub position: String,
    pub scale: f64,
    pub transform: i32,
    pub active: bool,
    pub description: String,
    pub width: i32,
    pub height: i32,
    pub refresh_rate: f64,
    pub focused: bool,
    pub available_modes: Vec<String>,
    pub primary: bool,
}

fn get_monitors_lua_path() -> PathBuf {
    dirs::home_dir()
        .expect("Could not find home directory")
        .join(".config/hypr/monitors.lua")
}

const PRIMARY_MARKER: &str = "-- Primary monitor:";

fn read_primary_output() -> Option<String> {
    let content = fs::read_to_string(get_monitors_lua_path()).ok()?;
    for line in content.lines() {
        if let Some(output) = line.trim().strip_prefix(PRIMARY_MARKER) {
            let output = output.trim().trim_matches('"');
            if !output.is_empty() {
                return Some(output.to_string());
            }
        }
    }
    None
}

fn parse_position(position: &str) -> (i32, i32) {
    let mut parts = position.splitn(2, 'x');
    let x = parts.next().and_then(|v| v.trim().parse().ok()).unwrap_or(0);
    let y = parts.next().and_then(|v| v.trim().parse().ok()).unwrap_or(0);
    (x, y)
}

fn apply_monitor_eval(config: &MonitorConfig) {
    let escape = |value: &str| value.replace('\\', "\\\\").replace('\'', "\\'");
    let code = format!(
        "hl.monitor({{ output = '{}', mode = '{}', position = '{}', scale = {}, transform = {} }})",
        escape(&config.output),
        escape(&config.mode),
        escape(&config.position),
        config.scale,
        config.transform
    );
    let _ = Command::new("hyprctl")
        .args(["eval", &code])
        .status();
}

// Simple line-by-line parser for monitors.lua
pub fn read_monitors_lua() -> Vec<MonitorConfig> {
    let path = get_monitors_lua_path();
    if !path.exists() {
        return Vec::new();
    }

    let content = match fs::read_to_string(&path) {
        Ok(c) => c,
        Err(_) => return Vec::new(),
    };

    let mut configs = Vec::new();
    let mut current_output = None;
    let mut current_mode = None;
    let mut current_position = None;
    let mut current_scale = None;
    let mut current_transform = None;
    let mut in_monitor_block = false;

    for line in content.lines() {
        let trimmed = line.trim();
        if trimmed.starts_with("hl.monitor({") {
            in_monitor_block = true;
            current_output = None;
            current_mode = None;
            current_position = None;
            current_scale = None;
            current_transform = None;
            continue;
        }

        if in_monitor_block {
            if trimmed.starts_with("})") {
                if let (Some(output), Some(mode), Some(position)) = (
                    current_output.take(),
                    current_mode.take(),
                    current_position.take(),
                ) {
                    configs.push(MonitorConfig {
                        output,
                        mode,
                        position,
                        scale: current_scale.unwrap_or(1.0),
                        transform: current_transform.unwrap_or(0),
                    });
                }
                in_monitor_block = false;
                continue;
            }

            // Parse key-value pairs
            if let Some(eq_idx) = trimmed.find('=') {
                let key = trimmed[..eq_idx].trim();
                let mut val = trimmed[eq_idx + 1..].trim();

                // Strip comments if present
                if let Some(comment_idx) = val.find("--") {
                    val = val[..comment_idx].trim();
                }

                if val.ends_with(',') {
                    val = val[..val.len() - 1].trim();
                }

                // Strip quotes for strings
                let is_string = val.starts_with('"') && val.ends_with('"');
                let clean_val = if is_string {
                    val[1..val.len() - 1].to_string()
                } else {
                    val.to_string()
                };

                match key {
                    "output" => current_output = Some(clean_val),
                    "mode" => current_mode = Some(clean_val),
                    "position" => current_position = Some(clean_val),
                    "scale" => {
                        if let Ok(s) = clean_val.parse::<f64>() {
                            current_scale = Some(s);
                        }
                    }
                    "transform" => {
                        if let Ok(t) = clean_val.parse::<i32>() {
                            current_transform = Some(t);
                        }
                    }
                    _ => {}
                }
            }
        }
    }

    configs
}

// Writes all configurations back to monitors.lua in the expected format
pub fn write_monitors_lua(configs: &[MonitorConfig]) -> std::io::Result<()> {
    let primary = read_primary_output();
    write_monitors_lua_with_primary(configs, primary.as_deref())
}

fn write_monitors_lua_with_primary(configs: &[MonitorConfig], primary: Option<&str>) -> std::io::Result<()> {
    let path = get_monitors_lua_path();
    let mut content = String::new();
    content.push_str("-- Monitor configuration\n");
    content.push_str("-- See https://wiki.hypr.land/Configuring/Basics/Monitors/\n");
    if let Some(output) = primary {
        content.push_str(&format!("{} {}\n", PRIMARY_MARKER, output));
    }
    content.push('\n');

    for config in configs {
        content.push_str("hl.monitor({\n");
        content.push_str(&format!("    output    = \"{}\",\n", config.output));
        content.push_str(&format!("    mode      = \"{}\",\n", config.mode));
        content.push_str(&format!("    position  = \"{}\",\n", config.position));
        content.push_str(&format!("    scale     = {},\n", config.scale));
        content.push_str(&format!("    transform = {},\n", config.transform));
        content.push_str("})\n\n");
    }

    fs::write(path, content)
}

pub fn set_primary(output: &str) -> std::io::Result<()> {
    let mut configs = read_monitors_lua();
    let Some(primary) = configs.iter().find(|c| c.output == output).cloned() else {
        return Err(std::io::Error::new(
            std::io::ErrorKind::NotFound,
            format!("unknown monitor output: {}", output),
        ));
    };

    // Re-anchor every monitor around the new primary.
    let (origin_x, origin_y) = parse_position(&primary.position);
    for config in &mut configs {
        let (x, y) = parse_position(&config.position);
        config.position = format!("{}x{}", x - origin_x, y - origin_y);
    }

    write_monitors_lua_with_primary(&configs, Some(output))?;

    let mut apply_order = configs;
    apply_order.sort_by_key(|c| if c.output == output { 0 } else { 1 });
    for config in &apply_order {
        apply_monitor_eval(config);
    }

    Ok(())
}

pub fn list_monitors() -> Vec<MonitorInfo> {
    // 1. Get active monitors from hyprctl
    let output = Command::new("hyprctl")
        .args(["monitors", "-j"])
        .output();

    let active_monitors: Vec<HyprctlMonitor> = match output {
        Ok(out) if out.status.success() => {
            serde_json::from_slice(&out.stdout).unwrap_or_else(|_| Vec::new())
        }
        _ => Vec::new(),
    };

    // 2. Read saved monitor configs
    let mut saved_configs = read_monitors_lua();
    let primary_output = read_primary_output().unwrap_or_default();
    let mut merged = Vec::new();
    let mut lua_changed = false;

    // 3. For each active monitor, ensure it exists in saved_configs.
    // If not, add it dynamically!
    for active in &active_monitors {
        let saved_idx = saved_configs.iter().position(|c| c.output == active.name);
        
        let config = match saved_idx {
            Some(idx) => saved_configs[idx].clone(),
            None => {
                // Determine a nice default mode/pos/scale
                // available_modes might contain "1920x1080@60.00Hz", let's format it.
                let hz = active.refresh_rate.round() as i32;
                let mode = format!("{}x{}@{}", active.width, active.height, hz);
                let position = format!("{}x{}", active.x, active.y);
                
                let new_config = MonitorConfig {
                    output: active.name.clone(),
                    mode,
                    position,
                    scale: active.scale,
                    transform: active.transform,
                };
                saved_configs.push(new_config.clone());
                lua_changed = true;
                new_config
            }
        };

        // Parse resolution/refreshrate from mode (e.g. "1920x1080@60" or "preferred")
        let mut width = active.width;
        let mut height = active.height;
        let mut refresh_rate = active.refresh_rate;
        
        if config.mode != "preferred" {
            // Try parsing "1920x1080@60"
            if let Some(at_idx) = config.mode.find('@') {
                let res_part = &config.mode[..at_idx];
                let ref_part = &config.mode[at_idx + 1..];
                if let Some(x_idx) = res_part.find('x') {
                    if let (Ok(w), Ok(h)) = (res_part[..x_idx].parse::<i32>(), res_part[x_idx + 1..].parse::<i32>()) {
                        width = w;
                        height = h;
                    }
                }
                if let Ok(r) = ref_part.parse::<f64>() {
                    refresh_rate = r;
                }
            }
        }

        // Available modes from hyprctl can be cleaned up (e.g. "1920x1080@60.00Hz" -> "1920x1080@60")
        let mut cleaned_modes = Vec::new();
        for mode_str in &active.available_modes {
            // E.g. "1920x1080@60.00Hz"
            let clean = mode_str.replace("Hz", "");
            if let Some(at_idx) = clean.find('@') {
                let res = &clean[..at_idx];
                let rate_str = &clean[at_idx + 1..];
                if let Ok(rate_val) = rate_str.parse::<f64>() {
                    cleaned_modes.push(format!("{}@{}", res, rate_val.round() as i32));
                } else {
                    cleaned_modes.push(clean);
                }
            } else {
                cleaned_modes.push(clean);
            }
        }
        cleaned_modes.sort();
        cleaned_modes.dedup();

        let is_primary = config.output == primary_output;
        merged.push(MonitorInfo {
            output: config.output,
            mode: config.mode,
            position: config.position,
            scale: config.scale,
            transform: config.transform,
            active: true,
            description: active.description.clone(),
            width,
            height,
            refresh_rate,
            focused: active.focused,
            available_modes: cleaned_modes,
            primary: is_primary,
        });
    }

    // 4. Also include any saved configs that are not currently active/plugged in (mark active = false)
    for saved in &saved_configs {
        if !active_monitors.iter().any(|a| a.name == saved.output) {
            merged.push(MonitorInfo {
                output: saved.output.clone(),
                mode: saved.mode.clone(),
                position: saved.position.clone(),
                scale: saved.scale,
                transform: saved.transform,
                active: false,
                description: "Disconnected monitor".to_string(),
                width: 0,
                height: 0,
                refresh_rate: 0.0,
                focused: false,
                available_modes: Vec::new(),
                primary: saved.output == primary_output,
            });
        }
    }

    // If a new monitor was added, write it back to lua!
    if lua_changed {
        let _ = write_monitors_lua(&saved_configs);
    }

    merged
}

pub fn set_monitor(output: &str, mode: &str, position: &str, scale: f64, transform: i32) -> std::io::Result<()> {
    // 1. Load saved configs
    let mut saved_configs = read_monitors_lua();
    let mut found = false;

    for config in &mut saved_configs {
        if config.output == output {
            config.mode = mode.to_string();
            config.position = position.to_string();
            config.scale = scale;
            config.transform = transform;
            found = true;
            break;
        }
    }

    if !found {
        saved_configs.push(MonitorConfig {
            output: output.to_string(),
            mode: mode.to_string(),
            position: position.to_string(),
            scale,
            transform,
        });
    }

    // 2. Write to monitors.lua
    write_monitors_lua(&saved_configs)?;

    // 3. Apply changes immediately to the running Hyprland session.
    // This config uses Lua, so `hyprctl keyword monitor ...` is rejected.
    let config = saved_configs
        .iter()
        .find(|c| c.output == output)
        .cloned()
        .unwrap_or(MonitorConfig {
            output: output.to_string(),
            mode: mode.to_string(),
            position: position.to_string(),
            scale,
            transform,
        });
    apply_monitor_eval(&config);

    Ok(())
}
