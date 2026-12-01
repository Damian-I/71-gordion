use crate::util;
use chrono::Utc;
use serde::{Deserialize, Serialize};
use std::fs;
use std::path::PathBuf;
use std::process::Command;

const MAX_TEXT_BYTES: usize = 256 * 1024;
const PASSWORD_MANAGER_HINT: &str = "x-kde-passwordManagerHint";
const IGNORED_WINDOW_MARKERS: &[&str] = &["bitwarden"];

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
    util::read_json_recovering(&data_file())
}

fn save_history(history: &[ClipEntry]) {
    util::write_json(&data_file(), &history.to_vec()).ok();
}

// Only images we captured ourselves are deleted; screenshots found by smart detection belong to the user.
fn remove_managed_image(entry: &ClipEntry) {
    if entry.entry_type != "image" {
        return;
    }
    if let Some(ref path) = entry.image_path {
        if path.starts_with(&img_dir().to_string_lossy().to_string()) {
            fs::remove_file(path).ok();
        }
    }
}

fn insert_entry(history: &mut Vec<ClipEntry>, entry: ClipEntry) {
    history.insert(0, entry);
    save_history(&history[..]);
}

// Bitwarden doesn't set the password-manager MIME hint on Linux, so the focused window is the only
// signal that a copy is a secret. Checked before anything else because the window may close on copy.
fn copied_from_ignored_window() -> bool {
    let stdout = match Command::new("hyprctl").args(["activewindow", "-j"]).output() {
        Ok(o) if o.status.success() => o.stdout,
        _ => return false,
    };
    let window: serde_json::Value = match serde_json::from_slice(&stdout) {
        Ok(v) => v,
        Err(_) => return false,
    };
    ["class", "initialClass", "title", "initialTitle"].iter().any(|key| {
        let value = window.get(*key).and_then(|v| v.as_str()).unwrap_or("").to_lowercase();
        IGNORED_WINDOW_MARKERS.iter().any(|marker| value.contains(marker))
    })
}

pub fn run_load() {
    let history = load_history();
    println!("{}", serde_json::to_string(&history).unwrap());
}

// Prints a line only when the history changed; the shell reloads on each line, so it must not
// contain clipboard contents (they end up in logs).
pub fn run_handle_change() {
    if copied_from_ignored_window() {
        return;
    }

    let types_out = match Command::new("wl-paste")
        .arg("--list-types")
        .output()
    {
        Ok(o) if o.status.success() => String::from_utf8_lossy(&o.stdout).to_string(),
        _ => return,
    };

    let mimetypes: Vec<&str> = types_out.lines().collect();

    if mimetypes.iter().any(|t| *t == PASSWORD_MANAGER_HINT) {
        return;
    }

    let mut history = load_history();
    let timestamp = Utc::now().timestamp_millis();

    let image_type = mimetypes.iter().find(|t| t.starts_with("image/"));
    if let Some(&img_type) = image_type {
        // The screenshot tool copies before its file is on disk.
        std::thread::sleep(std::time::Duration::from_secs(1));
        // The history may have changed during the wait; don't save a stale copy.
        history = load_history();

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
            insert_entry(&mut history, entry);
            println!("saved image");
        } else {
            let image_filename = format!("clipboard_{}.png", timestamp);
            let image_path = img_dir().join(&image_filename);
            let capture_type = if mimetypes.contains(&"image/png") {
                "image/png"
            } else {
                img_type
            };

            let file = match fs::File::create(&image_path) {
                Ok(f) => f,
                Err(_) => return,
            };

            let result = Command::new("wl-paste")
                .args(["--type", capture_type])
                .stdout(file)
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
                    insert_entry(&mut history, entry);
                    println!("saved image");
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
            if text.len() > MAX_TEXT_BYTES {
                eprintln!("Skipping oversized text ({} bytes)", text.len());
                return;
            }

            if let Some(first) = history.first() {
                if first.entry_type == "text" && first.text.as_deref() == Some(text.as_str()) {
                    return;
                }
            }

            // Re-copying something already in the history moves it to the top instead of duplicating it.
            let existing = history.iter().position(|e| {
                e.entry_type == "text" && e.text.as_deref() == Some(text.as_str())
            });

            let entry = match existing {
                Some(pos) => {
                    let mut e = history.remove(pos);
                    e.timestamp = timestamp;
                    e
                }
                None => ClipEntry {
                    id: timestamp.to_string(),
                    entry_type: "text".into(),
                    text: Some(text),
                    image_path: None,
                    timestamp,
                    pinned: false,
                },
            };
            insert_entry(&mut history, entry);
            println!("saved text");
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
        remove_managed_image(entry);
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

    for item in &history {
        if !item.pinned {
            remove_managed_image(item);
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
