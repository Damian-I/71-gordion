use crate::util;
use chrono::Utc;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;
use std::process::Command;

#[derive(Serialize, Deserialize, Clone)]
struct Notification {
    id: serde_json::Value,
    #[serde(rename = "appName")]
    app_name: String,
    summary: String,
    body: String,
    timestamp: i64,
    #[serde(rename = "imagePath")]
    #[serde(skip_serializing_if = "Option::is_none")]
    image_path: Option<String>,
    #[serde(default)]
    read: bool,
}

const MAX_NOTIFICATIONS: usize = 50;

fn data_file() -> PathBuf {
    util::data_dir().join("notifications.json")
}

fn load() -> Vec<Notification> {
    util::read_json(&data_file()).unwrap_or_default()
}

fn save(data: &[Notification]) {
    util::write_json(&data_file(), &data.to_vec()).ok();
}

pub fn run_load() {
    let data = load();
    println!("{}", serde_json::to_string(&data).unwrap());
}

pub fn run_save(id: &str, app_name: &str, summary: &str, body: &str, image_path: Option<&str>) {
    let notif = Notification {
        id: serde_json::Value::String(id.to_string()),
        app_name: app_name.to_string(),
        summary: summary.to_string(),
        body: body.to_string(),
        timestamp: Utc::now().timestamp_millis(),
        image_path: image_path.map(|s| s.to_string()),
        read: false,
    };

    let mut data = load();
    data.insert(0, notif);
    data.truncate(MAX_NOTIFICATIONS);
    save(&data);
    println!("Saved");
}

pub fn run_dump(json_data: &str) {
    match serde_json::from_str::<Vec<Notification>>(json_data) {
        Ok(data) => {
            save(&data);
            println!("Dumped");
        }
        Err(e) => println!("Error dumping: {}", e),
    }
}

pub fn run_copy(text: &str) {
    match Command::new("wl-copy")
        .stdin(std::process::Stdio::piped())
        .spawn()
    {
        Ok(mut child) => {
            use std::io::Write;
            if let Some(ref mut stdin) = child.stdin {
                stdin.write_all(text.as_bytes()).ok();
            }
            child.wait().ok();
            println!("Copied to clipboard");
        }
        Err(e) => println!("Error copying: {}", e),
    }
}

pub fn run_mark_read(ids: &[String]) {
    let mut data = load();
    let mut found = false;
    for n in &mut data {
        let n_id = match &n.id {
            serde_json::Value::Number(num) => num.to_string(),
            serde_json::Value::String(s) => s.clone(),
            _ => continue,
        };
        if ids.contains(&n_id) {
            n.read = !n.read;
            found = true;
        }
    }
    if found {
        save(&data);
        println!("Marked read/unread {}", ids.join(", "));
    } else {
        println!("Notification not found");
    }
}

pub fn run_delete(ids: &[String]) {
    let mut data = load();
    let original_len = data.len();
    data.retain(|n| {
        let n_id = match &n.id {
            serde_json::Value::Number(num) => num.to_string(),
            serde_json::Value::String(s) => s.clone(),
            _ => return true,
        };
        !ids.contains(&n_id)
    });
    if data.len() < original_len {
        save(&data);
        println!("Deleted {}", ids.join(", "));
    } else {
        println!("Notification not found");
    }
}

pub fn run_clear() {
    save(&[]);
    println!("Cleared");
}
