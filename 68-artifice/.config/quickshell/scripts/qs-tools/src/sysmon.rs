use std::fs;
use std::thread;
use std::time::Duration;
use serde::Serialize;
use serde_json;

#[derive(Serialize)]
struct NetworkData {
    ethernet_connected: bool,
    wifi_connected: bool,
    vpn_connected: bool,
    pia_running: bool,
    wifi_signal: u8,
    wifi_ssid: Option<String>,
    active_interface: String,
    ipv4: String,
    download_speed: f64,
    upload_speed: f64,
}

#[derive(Serialize)]
struct SysMonData {
    cpu: f64,
    ram_used: u64,
    ram_total: u64,
    uptime: f64,
    network: NetworkData,
    obs_recording: bool,
    obs_streaming: bool,
}

pub fn run() {
    let mut prev_idle = 0u64;
    let mut prev_total = 0u64;
    let mut prev_rx = 0u64;
    let mut prev_tx = 0u64;
    let mut prev_iface = String::new();

    // IPv4 cache: only call `ip addr` when the active interface changes.
    let mut cached_ipv4 = String::from("N/A");
    let mut cached_iface_for_ip = String::new();

    // PID caches: avoid scanning all of /proc every tick.
    let mut cached_obs_pid: Option<u32> = None;
    let mut cached_pia_pid: Option<u32> = None;

    // OBS log mtime cache: only re-read the log when it changes.
    let mut cached_obs_log_mtime: Option<std::time::SystemTime> = None;
    let mut cached_obs_recording = false;
    let mut cached_obs_streaming = false;

    // Initial read for CPU delta
    if let Some((idle, total)) = read_cpu_stats() {
        prev_idle = idle;
        prev_total = total;
    }

    loop {
        thread::sleep(Duration::from_secs(2));

        let mut cpu_usage = 0.0;
        if let Some((idle, total)) = read_cpu_stats() {
            let delta_idle = idle.saturating_sub(prev_idle);
            let delta_total = total.saturating_sub(prev_total);
            if delta_total > 0 {
                cpu_usage = 100.0 * (1.0 - (delta_idle as f64 / delta_total as f64));
            }
            prev_idle = idle;
            prev_total = total;
        }

        let (ram_used, ram_total) = read_mem_stats().unwrap_or((0, 0));
        let uptime = read_uptime().unwrap_or(0.0);

        let active_interface = get_active_interface();

        // Only pay the subprocess cost when the interface actually changes.
        if active_interface != cached_iface_for_ip {
            cached_ipv4 = get_ipv4(&active_interface);
            cached_iface_for_ip = active_interface.clone();
        }
        let ipv4 = cached_ipv4.clone();

        let mut download_speed = 0.0;
        let mut upload_speed = 0.0;

        if let Some((rx, tx)) = read_net_dev_stats(&active_interface) {
            if active_interface == prev_iface {
                download_speed = (rx.saturating_sub(prev_rx) as f64) / 2.0;
                upload_speed = (tx.saturating_sub(prev_tx) as f64) / 2.0;
            }
            prev_rx = rx;
            prev_tx = tx;
        } else {
            prev_rx = 0;
            prev_tx = 0;
        }
        prev_iface = active_interface.clone();

        let net_data = NetworkData {
            ethernet_connected: get_ethernet_connected(),
            wifi_connected: get_wifi_connected(),
            vpn_connected: get_vpn_connected(),
            pia_running: check_pid_or_scan(&mut cached_pia_pid, "pia-client"),
            wifi_signal: get_wifi_signal(),
            wifi_ssid: crate::wifi::get_connected_ssid(),
            active_interface,
            ipv4,
            download_speed,
            upload_speed,
        };

        // Determine OBS state using cached PID + log mtime.
        let obs_alive = check_pid_or_scan(&mut cached_obs_pid, "obs");
        let (obs_recording, obs_streaming) = if obs_alive {
            get_obs_status_cached(
                &mut cached_obs_log_mtime,
                &mut cached_obs_recording,
                &mut cached_obs_streaming,
            )
        } else {
            cached_obs_recording = false;
            cached_obs_streaming = false;
            (false, false)
        };

        let data = SysMonData {
            cpu: cpu_usage,
            ram_used,
            ram_total,
            uptime,
            network: net_data,
            obs_recording,
            obs_streaming,
        };

        if let Ok(json) = serde_json::to_string(&data) {
            println!("{}", json);
        }
    }
}

fn read_cpu_stats() -> Option<(u64, u64)> {
    let stat = fs::read_to_string("/proc/stat").ok()?;
    let line = stat.lines().next()?;
    if !line.starts_with("cpu ") {
        return None;
    }
    
    let parts: Vec<&str> = line.split_whitespace().skip(1).collect();
    if parts.len() < 4 {
        return None;
    }
    
    let user: u64 = parts.get(0)?.parse().ok()?;
    let nice: u64 = parts.get(1)?.parse().ok()?;
    let system: u64 = parts.get(2)?.parse().ok()?;
    let idle: u64 = parts.get(3)?.parse().ok()?;
    let iowait: u64 = parts.get(4).and_then(|s| s.parse().ok()).unwrap_or(0);
    let irq: u64 = parts.get(5).and_then(|s| s.parse().ok()).unwrap_or(0);
    let softirq: u64 = parts.get(6).and_then(|s| s.parse().ok()).unwrap_or(0);
    let steal: u64 = parts.get(7).and_then(|s| s.parse().ok()).unwrap_or(0);
    
    let idle_time = idle + iowait;
    let non_idle_time = user + nice + system + irq + softirq + steal;
    let total_time = idle_time + non_idle_time;
    
    Some((idle_time, total_time))
}

fn read_mem_stats() -> Option<(u64, u64)> {
    let meminfo = fs::read_to_string("/proc/meminfo").ok()?;
    let mut mem_total = 0;
    let mut mem_available = 0;
    
    for line in meminfo.lines() {
        if line.starts_with("MemTotal:") {
            if let Some(val) = parse_mem_line(line) { mem_total = val; }
        } else if line.starts_with("MemAvailable:") {
            if let Some(val) = parse_mem_line(line) { mem_available = val; }
        }
    }
    
    if mem_total > 0 {
        // Fallback if MemAvailable isn't present
        let available = if mem_available > 0 { mem_available } else { mem_total };
        let used = mem_total.saturating_sub(available);
        Some((used / 1024, mem_total / 1024)) // Return in MB
    } else {
        None
    }
}

fn parse_mem_line(line: &str) -> Option<u64> {
    let parts: Vec<&str> = line.split_whitespace().collect();
    parts.get(1)?.parse().ok()
}

fn read_uptime() -> Option<f64> {
    let uptime_str = fs::read_to_string("/proc/uptime").ok()?;
    let uptime = uptime_str.split_whitespace().next()?;
    uptime.parse().ok()
}

fn read_net_operstate(iface: &str) -> bool {
    if let Ok(state) = fs::read_to_string(format!("/sys/class/net/{}/operstate", iface)) {
        let s = state.trim();
        s == "up" || s == "unknown"
    } else {
        false
    }
}

fn get_ethernet_connected() -> bool {
    if let Ok(entries) = fs::read_dir("/sys/class/net") {
        for entry in entries.flatten() {
            if let Ok(name) = entry.file_name().into_string() {
                if (name.starts_with("en") || name.starts_with("eth")) && read_net_operstate(&name) {
                    return true;
                }
            }
        }
    }
    false
}

fn get_wifi_connected() -> bool {
    read_net_operstate("wlan0")
}

fn get_vpn_connected() -> bool {
    if let Ok(entries) = fs::read_dir("/sys/class/net") {
        for entry in entries.flatten() {
            if let Ok(name) = entry.file_name().into_string() {
                if (name.starts_with("tun") || name.starts_with("wg") || name.starts_with("pia")) && read_net_operstate(&name) {
                    return true;
                }
            }
        }
    }
    false
}

fn get_wifi_signal() -> u8 {
    if let Ok(wireless) = fs::read_to_string("/proc/net/wireless") {
        for line in wireless.lines() {
            if line.contains("wlan0:") {
                let parts: Vec<&str> = line.split_whitespace().collect();
                if let Some(quality_str) = parts.get(2) {
                    let q_clean = quality_str.trim_end_matches('.');
                    if let Ok(quality) = q_clean.parse::<f64>() {
                        let mut percent = ((quality / 70.0) * 100.0) as u8;
                        if percent > 100 { percent = 100; }
                        return percent;
                    }
                }
            }
        }
    }
    0
}

/// Returns true if the named process is alive, using a cached PID for a cheap
/// check and only falling back to a full /proc scan on a miss.
fn check_pid_or_scan(cached_pid: &mut Option<u32>, comm_name: &str) -> bool {
    if let Some(pid) = *cached_pid {
        if let Ok(comm) = fs::read_to_string(format!("/proc/{}/comm", pid)) {
            if comm.trim() == comm_name {
                return true;
            }
        }
        // PID is gone — clear cache and fall through to full scan.
        *cached_pid = None;
    }

    if let Ok(entries) = fs::read_dir("/proc") {
        for entry in entries.flatten() {
            let fname = entry.file_name();
            if fname.to_string_lossy().chars().all(|c| c.is_ascii_digit()) {
                if let Ok(comm) = fs::read_to_string(entry.path().join("comm")) {
                    if comm.trim() == comm_name {
                        if let Ok(pid) = fname.to_string_lossy().parse::<u32>() {
                            *cached_pid = Some(pid);
                        }
                        return true;
                    }
                }
            }
        }
    }
    false
}

fn get_active_interface() -> String {
    let mut default_ifaces = Vec::new();
    if let Ok(route) = fs::read_to_string("/proc/net/route") {
        for line in route.lines().skip(1) {
            let parts: Vec<&str> = line.split_whitespace().collect();
            if parts.len() >= 2 && parts[1] == "00000000" {
                default_ifaces.push(parts[0].to_string());
            }
        }
    }

    // If both ethernet and wifi are connected, prefer ethernet.
    for iface in &default_ifaces {
        if iface.starts_with("en") || iface.starts_with("eth") {
            return iface.clone();
        }
    }

    if !default_ifaces.is_empty() {
        return default_ifaces[0].clone();
    }

    "N/A".to_string()
}

fn get_ipv4(iface: &str) -> String {
    if iface == "N/A" { return "N/A".to_string(); }
    
    use std::process::Command;
    if let Ok(output) = Command::new("ip").args(["-4", "addr", "show", iface]).output() {
        if let Ok(s) = String::from_utf8(output.stdout) {
            for line in s.lines() {
                if line.contains("inet ") {
                    let parts: Vec<&str> = line.split_whitespace().collect();
                    if let Some(ip_cidr) = parts.get(1) {
                        return ip_cidr.split('/').next().unwrap_or("").to_string();
                    }
                }
            }
        }
    }
    "N/A".to_string()
}

fn read_net_dev_stats(iface: &str) -> Option<(u64, u64)> {
    if iface == "N/A" { return None; }
    if let Ok(dev) = fs::read_to_string("/proc/net/dev") {
        for line in dev.lines() {
            if line.contains(&format!("{}:", iface)) {
                let parts: Vec<&str> = line.split_whitespace().collect();
                if let (Some(rx_str), Some(tx_str)) = (parts.get(1), parts.get(9)) {
                    if let (Ok(rx), Ok(tx)) = (rx_str.parse::<u64>(), tx_str.parse::<u64>()) {
                        return Some((rx, tx));
                    }
                }
            }
        }
    }
    None
}

/// Returns OBS (recording, streaming) state, re-reading the log file only when
/// its modification time has changed since the last check.
fn get_obs_status_cached(
    cached_mtime: &mut Option<std::time::SystemTime>,
    cached_recording: &mut bool,
    cached_streaming: &mut bool,
) -> (bool, bool) {
    let home = std::env::var("HOME").unwrap_or_default();
    if home.is_empty() {
        return (*cached_recording, *cached_streaming);
    }

    let standard_log_dir = std::path::Path::new(&home).join(".config/obs-studio/logs");
    let flatpak_log_dir = std::path::Path::new(&home)
        .join(".var/app/com.obsproject.Studio/config/obs-studio/logs");

    let mut latest: Option<(std::time::SystemTime, std::path::PathBuf)> = None;
    for dir in &[standard_log_dir, flatpak_log_dir] {
        if let Ok(entries) = fs::read_dir(dir) {
            for entry in entries.flatten() {
                let path = entry.path();
                if path.is_file() && path.extension().map_or(false, |e| e == "txt") {
                    if let Ok(mtime) = path.metadata().and_then(|m| m.modified()) {
                        if latest.as_ref().map_or(true, |(t, _)| mtime > *t) {
                            latest = Some((mtime, path));
                        }
                    }
                }
            }
        }
    }

    let Some((mtime, log_path)) = latest else {
        return (*cached_recording, *cached_streaming);
    };

    // Only re-parse when the file has actually been written to.
    if cached_mtime.map_or(true, |prev| mtime != prev) {
        *cached_mtime = Some(mtime);
        let mut recording = false;
        let mut streaming = false;
        if let Ok(content) = fs::read_to_string(&log_path) {
            for line in content.lines() {
                if line.contains("==== Recording Start") {
                    recording = true;
                } else if line.contains("==== Recording Stop") {
                    recording = false;
                } else if line.contains("==== Streaming Start") {
                    streaming = true;
                } else if line.contains("==== Streaming Stop") {
                    streaming = false;
                }
            }
        }
        *cached_recording = recording;
        *cached_streaming = streaming;
    }

    (*cached_recording, *cached_streaming)
}
