use std::process::Command;
use serde::Serialize;

#[derive(Serialize)]
pub struct WifiNetwork {
    pub ssid: String,
    pub security: String,
    pub signal: u8,
    pub connected: bool,
}

pub fn scan() {
    let _ = Command::new("iwctl")
        .args(["station", "wlan0", "scan"])
        .output();
}

fn strip_ansi(s: &str) -> String {
    let mut result = String::new();
    let mut chars = s.chars().peekable();
    while let Some(c) = chars.next() {
        if c == '\u{1b}' {
            if chars.peek() == Some(&'[') {
                let _ = chars.next();
                while let Some(c2) = chars.next() {
                    if c2.is_ascii_alphabetic() {
                        break;
                    }
                }
            }
        } else {
            result.push(c);
        }
    }
    result
}

pub fn list() {
    let output = Command::new("iwctl")
        .args(["station", "wlan0", "get-networks"])
        .output();

    let mut networks = Vec::new();

    if let Ok(out) = output {
        if let Ok(s) = String::from_utf8(out.stdout) {
            let connected_ssid = get_connected_ssid();

            let lines = s.lines();
            let mut start_parsing = false;
            for line in lines {
                let clean_line = strip_ansi(line);
                if clean_line.contains("-----") {
                    if !start_parsing {
                        start_parsing = true;
                        continue;
                    }
                }
                if !start_parsing {
                    continue;
                }

                let trimmed = clean_line.trim();
                if trimmed.is_empty() {
                    continue;
                }
                if trimmed.contains("Network name") && trimmed.contains("Security") && trimmed.contains("Signal") {
                    continue;
                }

                let parts: Vec<&str> = trimmed.split_whitespace().collect();
                if parts.len() < 2 {
                    continue;
                }

                let signal_str = parts.last().cloned().unwrap_or("");
                let signal_stars = signal_str.chars().filter(|&c| c == '*').count() as u8;
                
                let security_idx = parts.len().saturating_sub(2);
                let security = parts.get(security_idx).cloned().unwrap_or("unknown").to_string();

                let ssid_parts = &parts[0..security_idx];
                let ssid = ssid_parts.join(" ");

                let clean_ssid = ssid.replace('>', "").trim().to_string();
                if clean_ssid.is_empty() {
                    continue;
                }

                let connected = Some(&clean_ssid) == connected_ssid.as_ref();

                networks.push(WifiNetwork {
                    ssid: clean_ssid,
                    security,
                    signal: signal_stars,
                    connected,
                });
            }
        }
    }

    if let Ok(json) = serde_json::to_string(&networks) {
        println!("{}", json);
    }
}

pub fn connect(ssid: &str, passphrase: Option<&str>) {
    // Using sh -c ensures the process inherits a proper shell environment for D-Bus access.
    let cmd = if let Some(pw) = passphrase {
        if !pw.trim().is_empty() {
            format!(
                "iwctl --passphrase {} station wlan0 connect {}",
                shell_escape(pw),
                shell_escape(ssid)
            )
        } else {
            format!("iwctl station wlan0 connect {}", shell_escape(ssid))
        }
    } else {
        format!("iwctl station wlan0 connect {}", shell_escape(ssid))
    };

    let output = Command::new("sh").args(["-c", &cmd]).output();
    let (success, message) = match output {
        Ok(out) => {
            let ok = out.status.success();
            let msg = if !ok {
                let err = strip_ansi(&String::from_utf8_lossy(&out.stderr));
                let stdout = strip_ansi(&String::from_utf8_lossy(&out.stdout));
                let combined = format!("{} {}", err.trim(), stdout.trim());
                let combined = combined.trim();
                if combined.contains("Not authorized") || combined.contains("not authorized")
                    || combined.contains("Invalid network name")
                {
                    "Incorrect password".to_string()
                } else if combined.contains("Argument format is invalid") {
                    "Invalid password (WPA requires 8-63 characters)".to_string()
                } else {
                    combined.to_string()
                }
            } else {
                String::new()
            };
            (ok, msg)
        }
        Err(e) => (false, e.to_string()),
    };

    let result = serde_json::json!({ "success": success, "error": message });
    println!("{}", result);
}

fn shell_escape(s: &str) -> String {
    format!("'{}'", s.replace('\'', "'\\''"))
}

pub fn forget(ssid: &str) {
    let _ = Command::new("iwctl")
        .args(["known-networks", ssid, "forget"])
        .output();
}


pub fn disconnect() {
    let _ = Command::new("iwctl")
        .args(["station", "wlan0", "disconnect"])
        .output();
}

pub fn get_connected_ssid() -> Option<String> {
    let output = Command::new("iwctl")
        .args(["station", "wlan0", "show"])
        .output()
        .ok()?;
        
    let s = String::from_utf8(output.stdout).ok()?;
    
    for line in s.lines() {
        if line.contains("Connected network") {
            // Find where "Connected network" ends
            if let Some(index) = line.find("Connected network") {
                // Extract everything after "Connected network" and clean up the padding
                let right_side = &line[index + "Connected network".len()..];
                let ssid = right_side.trim();
                
                // If it's empty, or iwctl output just says "network" (disconnected state)
                if ssid.is_empty() || ssid == "network" {
                    return None;
                }
                
                return Some(ssid.to_string());
            }
        }
    }
    None
}