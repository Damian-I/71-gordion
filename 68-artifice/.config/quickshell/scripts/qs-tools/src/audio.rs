use serde::Serialize;
use serde_json::Value;
use std::io::{self, BufRead, BufReader, Write};
use std::process::{Command, Stdio};
use std::sync::mpsc;
use std::thread;
use std::time::{Duration, Instant};

#[derive(Serialize)]
struct AudioDevice {
    id: i64,
    name: String,
    raw_name: String,
    volume: i64,
    mute: bool,
    icon: String,
    #[serde(rename = "isDefault")]
    is_default: bool,
}

#[derive(Serialize)]
struct AudioStream {
    id: i64,
    name: String,
    volume: i64,
    mute: bool,
    icon: String,
    sink: Option<i64>,
}

#[derive(Serialize)]
struct AudioState {
    sinks: Vec<AudioDevice>,
    sources: Vec<AudioDevice>,
    streams: Vec<AudioStream>,
}

fn run_pactl(args: &[&str]) -> Vec<Value> {
    let output = Command::new("pactl")
        .args(&["-f", "json"])
        .args(args)
        .stderr(std::process::Stdio::null())
        .output();

    match output {
        Ok(o) if o.status.success() => {
            serde_json::from_slice(&o.stdout).unwrap_or_default()
        }
        _ => vec![],
    }
}

fn get_default(device_type: &str) -> String {
    let cmd = format!("get-default-{}", device_type);
    Command::new("pactl")
        .arg(&cmd)
        .stderr(std::process::Stdio::null())
        .output()
        .ok()
        .and_then(|o| String::from_utf8(o.stdout).ok())
        .map(|s| s.trim().to_string())
        .unwrap_or_default()
}

fn extract_volume(vol_obj: &Value) -> i64 {
    let mut total: i64 = 0;
    let mut count: i64 = 0;

    if let Some(map) = vol_obj.as_object() {
        for (_channel, data) in map {
            if let Some(pct) = data.get("value_percent").and_then(|v| v.as_str()) {
                if let Ok(v) = pct.trim_end_matches('%').parse::<i64>() {
                    total += v;
                    count += 1;
                }
            }
        }
    }
    if count > 0 { total / count } else { 0 }
}

fn stream_icon(app_name: &str) -> &'static str {
    let lower = app_name.to_lowercase();
    if lower.contains("firefox") || lower.contains("chrome") { "󰈹" }
    else if lower.contains("spotify") { "" }
    else if lower.contains("discord") { "󰙯" }
    else if lower.contains("steam") { "󰓓" }
    else if lower.contains("term") { "󰆍" }
    else { "󰎈" }
}

fn get_audio_state() -> AudioState {
    let default_sink = get_default("sink");
    let default_source = get_default("source");

    let raw_sinks = run_pactl(&["list", "sinks"]);
    let raw_sources = run_pactl(&["list", "sources"]);
    let raw_inputs = run_pactl(&["list", "sink-inputs"]);

    let sinks: Vec<AudioDevice> = raw_sinks.iter().map(|s| {
        let name = s.get("name").and_then(|v| v.as_str()).unwrap_or("").to_string();
        AudioDevice {
            id: s.get("index").and_then(|v| v.as_i64()).unwrap_or(0),
            name: s.get("description").and_then(|v| v.as_str())
                .unwrap_or(&name).to_string(),
            raw_name: name.clone(),
            volume: extract_volume(s.get("volume").unwrap_or(&Value::Null)),
            mute: s.get("mute").and_then(|v| v.as_bool()).unwrap_or(false),
            icon: "󰕾".into(),
            is_default: name == default_sink,
        }
    }).collect();

    let sources: Vec<AudioDevice> = raw_sources.iter()
        .filter(|s| s.get("monitor_of_sink").is_none() ||
                     s.get("monitor_of_sink").unwrap().is_null())
        .map(|s| {
            let name = s.get("name").and_then(|v| v.as_str()).unwrap_or("").to_string();
            AudioDevice {
                id: s.get("index").and_then(|v| v.as_i64()).unwrap_or(0),
                name: s.get("description").and_then(|v| v.as_str())
                    .unwrap_or(&name).to_string(),
                raw_name: name.clone(),
                volume: extract_volume(s.get("volume").unwrap_or(&Value::Null)),
                mute: s.get("mute").and_then(|v| v.as_bool()).unwrap_or(false),
                icon: "󰍬".into(),
                is_default: name == default_source,
            }
        }).collect();

    let streams: Vec<AudioStream> = raw_inputs.iter().map(|s| {
        let props = s.get("properties").and_then(|v| v.as_object());
        let app_name = props
            .and_then(|p| p.get("application.name"))
            .and_then(|v| v.as_str())
            .unwrap_or("Unknown App");

        let mut name = app_name.to_string();
        if let Some(p) = props {
            let media_name = p.get("media.name").and_then(|v| v.as_str()).unwrap_or("");
            let binary = p.get("application.process.binary").and_then(|v| v.as_str()).unwrap_or("");
            
            if name == "Chromium" || name == "google-chrome" || name == "Chrome" {
                if !media_name.is_empty() && media_name != "Playback" {
                    name = media_name.to_string();
                } else if !binary.is_empty() && binary != "chromium" && binary != "chrome" && binary != "google-chrome" {
                    // Capitalize binary name for better presentation
                    name = binary.chars().next().map(|c| c.to_uppercase().collect::<String>() + &binary[1..]).unwrap_or(binary.into());
                }
            }
        }

        AudioStream {
            id: s.get("index").and_then(|v| v.as_i64()).unwrap_or(0),
            name,
            volume: extract_volume(s.get("volume").unwrap_or(&Value::Null)),
            mute: s.get("mute").and_then(|v| v.as_bool()).unwrap_or(false),
            icon: stream_icon(app_name).into(),
            sink: s.get("sink").and_then(|v| v.as_i64()),
        }
    }).collect();

    AudioState { sinks, sources, streams }
}

pub fn run_state() {
    let state = get_audio_state();
    println!("{}", serde_json::to_string(&state).unwrap());
}

fn emit_state() {
    let state = get_audio_state();
    let mut out = io::stdout().lock();
    writeln!(out, "{}", serde_json::to_string(&state).unwrap()).ok();
    out.flush().ok();
}
 
// `pactl subscribe` prints e.g. "Event 'change' on sink #53"; sink-input and source-output
// are covered by the same prefixes, "on server" is a default-device change.
fn is_relevant(event: &str) -> bool {
    event.contains(" on sink") || event.contains(" on source") || event.contains(" on server")
}
 
pub fn run_loop() {
    emit_state();
 
    let (tx, rx) = mpsc::channel::<()>();
    thread::spawn(move || loop {
        let child = Command::new("pactl")
            .arg("subscribe")
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn();
 
        if let Ok(mut child) = child {
            if let Some(stdout) = child.stdout.take() {
                for line in BufReader::new(stdout).lines().map_while(Result::ok) {
                    if is_relevant(&line) && tx.send(()).is_err() {
                        return;
                    }
                }
            }
            child.wait().ok();
        }
 
        // Audio server gone (restart/suspend); events after it comes back trigger a refresh.
        thread::sleep(Duration::from_secs(1));
    });
 
    // Wait for quiet (60 ms) before refreshing, but never hold a burst, e.g. a slider drag,
    // for longer than 250 ms.
    while rx.recv().is_ok() {
        let burst_start = Instant::now();
        while burst_start.elapsed() < Duration::from_millis(250)
            && rx.recv_timeout(Duration::from_millis(60)).is_ok()
        {}
        emit_state();
    }
}
