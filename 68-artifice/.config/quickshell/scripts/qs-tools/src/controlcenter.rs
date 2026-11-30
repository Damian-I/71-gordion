use std::fs;
use std::path::PathBuf;
use std::process::Command;

pub fn run_keybinds() {
    let path = dirs::home_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join(".config/hypr/bindings.lua");

    let content = match fs::read_to_string(&path) {
        Ok(c) => c,
        Err(e) => {
            eprintln!("Failed to read {}: {}", path.display(), e);
            return;
        }
    };

    for line in content.lines() {
        let Some((code_part, desc_part)) = line.split_once("--Desc:") else {
            continue;
        };

        let description = desc_part.trim();

        let Some(open_paren) = code_part.find('(') else {
            continue;
        };
        let after_paren = &code_part[open_paren + 1..];
        let Some(first_comma) = after_paren.find(',') else {
            continue;
        };
        let raw_arg = after_paren[..first_comma].trim();

        let mut keys = String::new();
        for part in raw_arg.split("..") {
            let p = part.trim();
            if p == "mainMod" {
                keys.push_str("SUPER");
            } else if p == "appMod" {
                keys.push_str("SUPER+CTRL+ALT");
            } else if (p.starts_with('"') && p.ends_with('"'))
                || (p.starts_with('\'') && p.ends_with('\''))
            {
                if p.len() >= 2 {
                    keys.push_str(&p[1..p.len() - 1]);
                }
            } else {
                let unquoted = p.trim_matches(|c| c == '"' || c == '\'');
                keys.push_str(unquoted);
            }
        }

        let keys = keys.trim();
        if !keys.is_empty() {
            println!("{}\t{}", keys, description);
        }
    }
}

pub fn run_info() {
    let hostname = fs::read_to_string("/etc/hostname")
        .map(|s| s.trim().to_string())
        .unwrap_or_else(|_| "Unknown".to_string());

    let distro = fs::read_to_string("/etc/os-release")
        .ok()
        .and_then(|content| {
            for line in content.lines() {
                if let Some(rest) = line.strip_prefix("PRETTY_NAME=") {
                    let unquoted = rest.trim_matches(|c| c == '"' || c == '\'');
                    return Some(unquoted.to_string());
                }
            }
            None
        })
        .unwrap_or_else(|| "Linux".to_string());

    let kernel = Command::new("uname")
        .arg("-r")
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).trim().to_string())
        .unwrap_or_else(|_| "Unknown".to_string());

    let uptime = fs::read_to_string("/proc/uptime")
        .ok()
        .and_then(|content| {
            let first = content.split_whitespace().next()?;
            let secs: f64 = first.parse().ok()?;
            let total_secs = secs as u64;
            let days = total_secs / 86400;
            let hours = (total_secs % 86400) / 3600;
            let mins = (total_secs % 3600) / 60;
            Some(format!("{}d {}h {}m", days, hours, mins))
        })
        .unwrap_or_else(|| "Unknown".to_string());

    let shell = std::env::var("SHELL")
        .ok()
        .and_then(|s| {
            std::path::Path::new(&s)
                .file_name()
                .and_then(|n| n.to_str())
                .map(|n| n.to_string())
        })
        .unwrap_or_else(|| "Unknown".to_string());

    let wm = "Hyprland";

    let cpu = fs::read_to_string("/proc/cpuinfo")
        .ok()
        .and_then(|content| {
            for line in content.lines() {
                if line.starts_with("model name") {
                    if let Some((_, val)) = line.split_once(':') {
                        return Some(val.trim().to_string());
                    }
                }
            }
            None
        })
        .unwrap_or_else(|| "Unknown".to_string());

    let gpu = Command::new("sh")
        .args(["-c", "lspci | grep -i vga"])
        .output()
        .ok()
        .and_then(|o| {
            let text = String::from_utf8_lossy(&o.stdout);
            let first_line = text.lines().find(|l| !l.trim().is_empty())?;
            let parts: Vec<&str> = first_line.splitn(3, ':').collect();
            if parts.len() >= 3 {
                let mut dev = parts[2].trim();
                if let Some(pos) = dev.rfind(" (rev ") {
                    dev = dev[..pos].trim();
                }
                Some(dev.to_string())
            } else {
                Some(first_line.trim().to_string())
            }
        })
        .unwrap_or_else(|| "Unknown".to_string());

    let ram = fs::read_to_string("/proc/meminfo")
        .ok()
        .and_then(|content| {
            let mut total_kb = None;
            let mut available_kb = None;
            let mut free_kb = None;
            let mut buffers_kb = None;
            let mut cached_kb = None;

            for line in content.lines() {
                let mut parts = line.split_whitespace();
                let Some(key) = parts.next() else { continue; };
                let Some(val_str) = parts.next() else { continue; };
                let Ok(val) = val_str.parse::<u64>() else { continue; };

                match key {
                    "MemTotal:" => total_kb = Some(val),
                    "MemAvailable:" => available_kb = Some(val),
                    "MemFree:" => free_kb = Some(val),
                    "Buffers:" => buffers_kb = Some(val),
                    "Cached:" => cached_kb = Some(val),
                    _ => {}
                }
            }

            let total = total_kb?;
            let used = if let Some(avail) = available_kb {
                total.saturating_sub(avail)
            } else {
                let free = free_kb.unwrap_or(0);
                let buf = buffers_kb.unwrap_or(0);
                let cache = cached_kb.unwrap_or(0);
                total.saturating_sub(free + buf + cache)
            };

            let used_gb = used as f64 / (1024.0 * 1024.0);
            let total_gb = total as f64 / (1024.0 * 1024.0);
            Some(format!("{:.1} / {:.1} GB", used_gb, total_gb))
        })
        .unwrap_or_else(|| "Unknown".to_string());

    println!("Hostname\t{}", hostname);
    println!("Distro\t{}", distro);
    println!("Kernel\t{}", kernel);
    println!("Uptime\t{}", uptime);
    println!("Shell\t{}", shell);
    println!("WM\t{}", wm);
    println!("CPU\t{}", cpu);
    println!("GPU\t{}", gpu);
    println!("RAM\t{}", ram);
}

pub fn run_action(action: &str) {
    match action {
        "restart-quickshell" => {
            let status = Command::new("sh")
                .args(["-c", "pkill quickshell; sleep 0.5; nohup quickshell >/dev/null 2>&1 &"])
                .status();
            match status {
                Ok(s) if s.success() => println!("action\trestart-quickshell"),
                Ok(s) => {
                    eprintln!("restart-quickshell failed with exit code {:?}", s.code());
                    std::process::exit(1);
                }
                Err(e) => {
                    eprintln!("Failed to execute restart-quickshell: {}", e);
                    std::process::exit(1);
                }
            }
        }
        "reload-wallpaper" => {
            let get_out = Command::new("qs-tools")
                .args(["wallpaper", "get"])
                .output()
                .or_else(|_| {
                    let exe = std::env::current_exe()?;
                    Command::new(exe).args(["wallpaper", "get"]).output()
                });

            let get_out = match get_out {
                Ok(o) if o.status.success() => o,
                Ok(o) => {
                    eprintln!(
                        "qs-tools wallpaper get failed: {}",
                        String::from_utf8_lossy(&o.stderr)
                    );
                    std::process::exit(1);
                }
                Err(e) => {
                    eprintln!("Failed to execute qs-tools wallpaper get: {}", e);
                    std::process::exit(1);
                }
            };

            let current_wp = String::from_utf8_lossy(&get_out.stdout).trim().to_string();
            if current_wp.is_empty() {
                eprintln!("No wallpaper returned by qs-tools wallpaper get");
                std::process::exit(1);
            }

            let set_out = Command::new("qs-tools")
                .args(["wallpaper", "set", &current_wp])
                .output()
                .or_else(|_| {
                    let exe = std::env::current_exe()?;
                    Command::new(exe).args(["wallpaper", "set", &current_wp]).output()
                });

            match set_out {
                Ok(o) if o.status.success() => println!("action\treload-wallpaper"),
                Ok(o) => {
                    eprintln!(
                        "qs-tools wallpaper set failed: {}",
                        String::from_utf8_lossy(&o.stderr)
                    );
                    std::process::exit(1);
                }
                Err(e) => {
                    eprintln!("Failed to execute qs-tools wallpaper set: {}", e);
                    std::process::exit(1);
                }
            }
        }
        "restart-networkmanager" => {
            let status = Command::new("systemctl")
                .args(["restart", "NetworkManager"])
                .status();
            match status {
                Ok(s) if s.success() => println!("action\trestart-networkmanager"),
                Ok(s) => {
                    eprintln!("Failed to restart NetworkManager: exit code {:?}", s.code());
                    std::process::exit(1);
                }
                Err(e) => {
                    eprintln!("Failed to execute systemctl restart NetworkManager: {}", e);
                    std::process::exit(1);
                }
            }
        }
        "open-wallpapers" => {
            let home = dirs::home_dir().unwrap_or_else(|| PathBuf::from("/tmp"));
            let dir = if home.join("Pictures/wallpapers").exists() {
                home.join("Pictures/wallpapers")
            } else {
                home.join("Pictures/Wallpapers")
            };

            let status = Command::new("xdg-open").arg(&dir).status();
            match status {
                Ok(s) if s.success() => println!("action\topen-wallpapers"),
                Ok(s) => {
                    eprintln!("xdg-open failed with exit code {:?}", s.code());
                    std::process::exit(1);
                }
                Err(e) => {
                    eprintln!("Failed to execute xdg-open: {}", e);
                    std::process::exit(1);
                }
            }
        }
        "dependency-check" => {
            let tools = [
                "hyprctl",
                "wpctl",
                "playerctl",
                "brightnessctl",
                "quickshell",
                "qs-tools",
                "swww",
            ];
            for tool in tools {
                let installed = Command::new("which")
                    .arg(tool)
                    .output()
                    .map(|o| o.status.success())
                    .unwrap_or(false);
                let status = if installed { "installed" } else { "missing" };
                println!("{}\t{}", tool, status);
            }
        }
        unknown => {
            eprintln!("Unknown action: {}", unknown);
            std::process::exit(1);
        }
    }
}
