use std::fs;
use std::thread;
use std::time::Duration;
use serde::Serialize;
use serde_json;

#[derive(Serialize)]
struct SysMonData {
    cpu: f64,
    ram_used: u64,
    ram_total: u64,
    uptime: f64,
}

pub fn run() {
    let mut prev_idle = 0;
    let mut prev_total = 0;

    // Initial read for CPU delta
    if let Some((idle, total)) = read_cpu_stats() {
        prev_idle = idle;
        prev_total = total;
    }

    loop {
        // Sleep for 2 seconds between updates (we do it first so that the initial output happens after sleep? No, the user wants 2s intervals)
        // Wait, if I do it 1s apart twice, I sleep 1s, compute delta, wait 1s.
        // If I sleep 2s, the delta is computed over 2 seconds, which is perfectly fine. The user said "every 2 seconds".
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

        let data = SysMonData {
            cpu: cpu_usage,
            ram_used,
            ram_total,
            uptime,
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
