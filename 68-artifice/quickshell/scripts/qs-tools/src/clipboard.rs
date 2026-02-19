use crate::util;
use chrono::Utc;
use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;
use std::process::Command;

#[derive(Serialize, Deserialize, Clone)]
struct ClipEntry {
    id: String,
    #[serde(rename = "type")]
    entry_type: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    text: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    #[serde(rename = "imagePath")]
    image_path: Option<String>,
    timestamp: i64,
    #[serde(default)]
    pinned: bool,
}

fn data_file() -> PathBuf {
    util::data_dir().join("clipboard.json")
}

fn img_dir() -> PathBuf {
    let dir = util::data_dir().join("clipboard_images");
    fs::create_dir_all(&dir).ok();
    dir
}

fn load_history() -> Vec<ClipEntry> {
    util::read_json(&data_file()).unwrap_or_default()
}

fn save_history(history: &[ClipEntry]) {
    util::write_json(&data_file(), &history.to_vec()).ok();
}

pub fn run_load() {
    let history = load_history();
    println!("{}", serde_json::to_string(&history).unwrap());
}

pub fn run_handle_change() {
    // Get MIME types
    let types_out = match Command::new("wl-paste")
        .arg("--list-types")
        .output()
    {
        Ok(o) if o.status.success() => String::from_utf8_lossy(&o.stdout).to_string(),
        _ => return,
    };

    let mimetypes: Vec<&str> = types_out.lines().collect();
    let mut history = load_history();
    let timestamp = Utc::now().timestamp_millis();

    // Check for image
    let image_type = mimetypes.iter().find(|t| t.starts_with("image/"));
    if let Some(&img_type) = image_type {
        // Wait for file to be written
        std::thread::sleep(std::time::Duration::from_secs(1));

        // Smart detection: check for recent screenshots
        let screenshot_dir = dirs::home_dir()
            .map(|h| h.join("Pictures/Screenshots"))
            .unwrap_or_default();

        let mut detected_file: Option<String> = None;
        if screenshot_dir.exists() {
            let now = std::time::SystemTime::now();
            if let Ok(entries) = fs::read_dir(&screenshot_dir) {
                let mut candidates: Vec<(String, std::time::SystemTime)> = vec![];
                for entry in entries.flatten() {
                    let name = entry.file_name().to_string_lossy().to_string();
                    if name.starts_with("shot-") || name.starts_with("satty-") {
                        if let Ok(meta) = entry.metadata() {
                            if let Ok(mtime) = meta.modified() {
                                if let Ok(age) = now.duration_since(mtime) {
                                    if age.as_secs() < 10 {
                                        candidates.push((
                                            entry.path().to_string_lossy().to_string(),
                                            mtime,
                                        ));
                                    }
                                }
                            }
                        }
                    }
                }
                candidates.sort_by(|a, b| b.1.cmp(&a.1));
                if let Some((path, _)) = candidates.first() {
                    detected_file = Some(path.clone());
                }
            }
        }

        if let Some(ref path) = detected_file {
            let entry = ClipEntry {
                id: timestamp.to_string(),
                entry_type: "image".into(),
                text: None,
                image_path: Some(path.clone()),
                timestamp,
                pinned: false,
            };
            history.insert(0, entry);
            save_history(&history);
            eprintln!("Saved image via Smart Detection: {}", path);
            println!("Saved image: {}", path);
        } else {
            // Fallback: capture from clipboard
            let image_filename = format!("clipboard_{}.png", timestamp);
            let image_path = img_dir().join(&image_filename);
            let capture_type = if mimetypes.contains(&"image/png") {
                "image/png"
            } else {
                img_type
            };

            let result = Command::new("wl-paste")
                .args(["--type", capture_type])
                .stdout(fs::File::create(&image_path).unwrap())
                .status();

            if let Ok(status) = result {
                let size = fs::metadata(&image_path).map(|m| m.len()).unwrap_or(0);
                if status.success() && size > 0 {
                    let entry = ClipEntry {
                        id: timestamp.to_string(),
                        entry_type: "image".into(),
                        text: None,
                        image_path: Some(image_path.to_string_lossy().to_string()),
                        timestamp,
                        pinned: false,
                    };
                    history.insert(0, entry);
                    save_history(&history);
                    println!("Saved image: {}", image_path.display());
                } else {
                    fs::remove_file(&image_path).ok();
                }
            } else {
                fs::remove_file(&image_path).ok();
            }
        }
    } else if mimetypes.iter().any(|t| {
        t.starts_with("text/") || *t == "UTF8_STRING" || *t == "STRING"
    }) {
        let text_out = Command::new("wl-paste")
            .arg("--no-newline")
            .output();

        if let Ok(o) = text_out {
            let text = String::from_utf8_lossy(&o.stdout).trim().to_string();
            if text.is_empty() {
                return;
            }
            // Dedup
            if let Some(first) = history.first() {
                if first.entry_type == "text" && first.text.as_deref() == Some(&text) {
                    return;
                }
            }

            let entry = ClipEntry {
                id: timestamp.to_string(),
                entry_type: "text".into(),
                text: Some(text.clone()),
                image_path: None,
                timestamp,
                pinned: false,
            };
            history.insert(0, entry);
            save_history(&history);
            let display = if text.len() > 30 { &text[..30] } else { &text };
            println!("Saved text: {}...", display);
        }
    }
}

pub fn run_copy(id: &str) {
    let history = load_history();
    let entry = match history.iter().find(|e| e.id == id) {
        Some(e) => e,
        None => {
            eprintln!("Entry not found");
            return;
        }
    };

    if entry.entry_type == "image" {
        if let Some(ref path) = entry.image_path {
            if std::path::Path::new(path).exists() {
                Command::new("sh")
                    .args(["-c", &format!("wl-copy --foreground --type image/png < {}", 
                        shell_escape(path))])
                    .status()
                    .ok();
            }
        }
    } else if let Some(ref text) = entry.text {
        Command::new("wl-copy")
            .stdin(std::process::Stdio::piped())
            .spawn()
            .and_then(|mut child| {
                use std::io::Write;
                if let Some(ref mut stdin) = child.stdin {
                    stdin.write_all(text.as_bytes())?;
                }
                child.wait()
            })
            .ok();
        println!("Copied text");
    }
}

pub fn run_delete(id: &str) {
    let mut history = load_history();

    if let Some(entry) = history.iter().find(|e| e.id == id) {
        if entry.pinned {
            eprintln!("Cannot delete pinned item");
            return;
        }
        // Clean up image file if in our img_dir
        if entry.entry_type == "image" {
            if let Some(ref path) = entry.image_path {
                if path.starts_with(&img_dir().to_string_lossy().to_string()) {
                    fs::remove_file(path).ok();
                }
            }
        }
    }

    history.retain(|e| e.id != id);
    save_history(&history);
    println!("Deleted entry {}", id);
}

pub fn run_pin(id: &str) {
    let mut history = load_history();
    if let Some(entry) = history.iter_mut().find(|e| e.id == id) {
        entry.pinned = !entry.pinned;
        println!("Pinned: {}", entry.pinned);
        save_history(&history);
    } else {
        eprintln!("Entry not found");
    }
}

pub fn run_clear() {
    let history = load_history();
    let img_dir_str = img_dir().to_string_lossy().to_string();

    // Remove image files for non-pinned items
    for item in &history {
        if !item.pinned && item.entry_type == "image" {
            if let Some(ref path) = item.image_path {
                if path.starts_with(&img_dir_str) {
                    fs::remove_file(path).ok();
                }
            }
        }
    }

    let pinned: Vec<ClipEntry> = history.into_iter().filter(|e| e.pinned).collect();
    let count = pinned.len();
    save_history(&pinned);
    println!("Cleared history (preserved {} pinned items)", count);
}

fn shell_escape(s: &str) -> String {
    format!("'{}'", s.replace('\'', "'\\''"))
}
