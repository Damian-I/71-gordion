use crate::util;
use serde::{Deserialize, Serialize};

#[derive(Serialize, Deserialize, Default)]
struct Settings {
    hidden: Vec<String>,
}

fn settings_path() -> std::path::PathBuf {
    util::data_dir().join("audio_settings.json")
}

fn load() -> Settings {
    util::read_json(&settings_path()).unwrap_or_default()
}

fn save(settings: &Settings) {
    util::write_json(&settings_path(), settings).ok();
}

pub fn run_load() {
    let settings = load();
    println!("{}", serde_json::to_string(&settings).unwrap());
}

pub fn run_hide(name: &str) {
    let mut settings = load();
    if !settings.hidden.contains(&name.to_string()) {
        settings.hidden.push(name.to_string());
        save(&settings);
    }
    println!("{}", serde_json::to_string(&settings).unwrap());
}

pub fn run_unhide(name: &str) {
    let mut settings = load();
    settings.hidden.retain(|n| n != name);
    save(&settings);
    println!("{}", serde_json::to_string(&settings).unwrap());
}
