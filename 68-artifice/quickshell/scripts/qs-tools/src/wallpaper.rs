use crate::util;
use md5::{Md5, Digest};
use serde::{Deserialize, Serialize};
use serde_json::Value;
use std::fs;
use std::path::PathBuf;
use std::process::Command;

#[derive(Serialize, Deserialize)]
struct WallpaperConfig {
    current_wallpaper: String,
    #[serde(default)]
    shuffle: bool,
    #[serde(default = "default_interval")]
    shuffle_interval: u32,
    #[serde(default = "default_transition")]
    transition_type: String,
    #[serde(default)]
    transition_shuffle: bool,
}

impl Default for WallpaperConfig {
    fn default() -> Self {
        Self {
            current_wallpaper: String::new(),
            shuffle: false,
            shuffle_interval: default_interval(),
            transition_type: default_transition(),
            transition_shuffle: false,
        }
    }
}

fn default_interval() -> u32 { 15 }
fn default_transition() -> String { "fade".to_string() }

fn config_path() -> PathBuf {
    util::data_dir().join("wallpaper.json")
}

fn wallpaper_dir() -> PathBuf {
    dirs::home_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join("Pictures/Wallpapers")
}

fn cache_dir() -> PathBuf {
    let dir = util::cache_dir().join("themes");
    fs::create_dir_all(&dir).ok();
    dir
}

fn load_config() -> WallpaperConfig {
    util::read_json(&config_path()).unwrap_or_default()
}

fn save_config(config: &WallpaperConfig) {
    util::write_json(&config_path(), config).ok();
}

fn list_wallpapers() -> Vec<String> {
    let dir = wallpaper_dir();
    if !dir.exists() {
        return vec![];
    }
    let extensions = ["jpg", "jpeg", "png", "webp"];
    let mut wallpapers: Vec<String> = fs::read_dir(&dir)
        .into_iter()
        .flatten()
        .flatten()
        .filter(|e| {
            e.path().is_file()
                && e.path()
                    .extension()
                    .and_then(|ext| ext.to_str())
                    .map(|ext| extensions.contains(&ext.to_lowercase().as_str()))
                    .unwrap_or(false)
        })
        .map(|e| e.path().to_string_lossy().to_string())
        .collect();
    wallpapers.sort();
    wallpapers
}

fn get_current_wallpaper() -> String {
    let mut config = load_config();
    if !config.current_wallpaper.is_empty()
        && std::path::Path::new(&config.current_wallpaper).exists()
    {
        return config.current_wallpaper;
    }
    let wallpapers = list_wallpapers();
    if let Some(first) = wallpapers.first() {
        config.current_wallpaper = first.clone();
        save_config(&config);
        return first.clone();
    }
    String::new()
}

fn get_cache_path(image_path: &str) -> PathBuf {
    let mut hasher = Md5::new();
    hasher.update(image_path.as_bytes());
    let hash = format!("{:x}", hasher.finalize());
    cache_dir().join(format!("{}.json", hash))
}

#[derive(Serialize)]
struct ThemeColors {
    background: String,
    #[serde(rename = "textOnBackground")]
    text_on_background: String,
    surface: String,
    #[serde(rename = "textOnSurface")]
    text_on_surface: String,
    #[serde(rename = "surfaceVariant")]
    surface_variant: String,
    #[serde(rename = "textOnSurfaceVariant")]
    text_on_surface_variant: String,
    primary: String,
    #[serde(rename = "textOnPrimary")]
    text_on_primary: String,
    secondary: String,
    #[serde(rename = "textOnSecondary")]
    text_on_secondary: String,
    #[serde(rename = "errorColor")]
    error_color: String,
    #[serde(rename = "textOnError")]
    text_on_error: String,
    outline: String,
    shadow: String,
}

fn get_matugen_color(colors: &Value, name: &str, default: &str) -> String {
    colors
        .get(name)
        .and_then(|entry| {
            if let Some(obj) = entry.as_object() {
                obj.get("dark")
                    .or_else(|| obj.get("default"))
                    .or_else(|| obj.get("light"))
                    .and_then(|v| {
                        if let Some(s) = v.as_str() {
                            Some(s.to_string())
                        } else {
                            v.get("color").and_then(|c| c.as_str()).map(|s| s.to_string())
                        }
                    })
            } else {
                None
            }
        })
        .unwrap_or_else(|| default.to_string())
}

fn generate_theme(path: &str) {
    let config_dir = util::config_dir();
    let target_path = config_dir.join("theme").join("theme_colors.json");
    let cache_path = get_cache_path(path);

    if let Some(parent) = target_path.parent() {
        fs::create_dir_all(parent).ok();
    }

    if cache_path.exists() {
        if let Ok(cached_json) = fs::read_to_string(&cache_path) {
            if fs::write(&target_path, &cached_json).is_ok() {
                println!("Theme restored from cache for: {}", path);
                return;
            }
        }
    }

    eprintln!("Generating theme from {}...", path);

    let output = match Command::new("matugen")
        .args(["image", path, "-m", "dark", "--type", "scheme-vibrant", "--json", "hex", "--source-color-index", "0"])
        .output()
    {
        Ok(o) if o.status.success() => o,
        Ok(o) => {
            eprintln!("Matugen failed with code {:?}: {}", o.status.code(),
                String::from_utf8_lossy(&o.stderr));
            return;
        }
        Err(e) => {
            eprintln!("Failed to run matugen: {}", e);
            return;
        }
    };

    let data: Value = match serde_json::from_slice(&output.stdout) {
        Ok(v) => v,
        Err(e) => {
            eprintln!("Failed to parse matugen output: {}", e);
            return;
        }
    };

    let colors = data.get("colors").cloned().unwrap_or(Value::Object(Default::default()));

    let theme = ThemeColors {
        background: get_matugen_color(&colors, "background", "#1e1e2e"),
        text_on_background: get_matugen_color(&colors, "on_background", "#cdd6f4"),
        surface: get_matugen_color(&colors, "surface", "#313244"),
        text_on_surface: get_matugen_color(&colors, "on_surface", "#cdd6f4"),
        surface_variant: get_matugen_color(&colors, "surface_variant", "#45475a"),
        text_on_surface_variant: get_matugen_color(&colors, "on_surface_variant", "#cdd6f4"),
        primary: get_matugen_color(&colors, "primary", "#89b4fa"),
        text_on_primary: get_matugen_color(&colors, "on_primary", "#1e1e2e"),
        secondary: get_matugen_color(&colors, "secondary", "#a6adc8"),
        text_on_secondary: get_matugen_color(&colors, "on_secondary", "#1e1e2e"),
        error_color: get_matugen_color(&colors, "error", "#f38ba8"),
        text_on_error: get_matugen_color(&colors, "on_error", "#1e1e2e"),
        outline: get_matugen_color(&colors, "outline", "#313244"),
        shadow: get_matugen_color(&colors, "shadow", "#000000"),
    };

    let json = serde_json::to_string(&theme).unwrap();
    fs::write(&target_path, &json).ok();
    fs::write(&cache_path, &json).ok();

    println!("Theme generated and saved successfully.");
}

pub fn run_list() {
    println!("{}", serde_json::to_string(&list_wallpapers()).unwrap());
}

pub fn run_get() {
    println!("{}", get_current_wallpaper());
}

pub fn run_set(path: &str) {
    if !std::path::Path::new(path).exists() {
        eprintln!("Error: File not found: {}", path);
        std::process::exit(1);
    }
    let mut config = load_config();
    config.current_wallpaper = path.to_string();
    save_config(&config);
    println!("Wallpaper set to: {}", path);
    generate_theme(path);
}

pub fn run_generate_theme() {
    let current = get_current_wallpaper();
    if current.is_empty() {
        eprintln!("No wallpaper set.");
    } else {
        generate_theme(&current);
    }
}

pub fn run_config_get() {
    let config = load_config();
    println!("{}", serde_json::to_string(&config).unwrap());
}

pub fn run_config_set(
    shuffle: Option<bool>,
    interval: Option<u32>,
    transition_type: Option<String>,
    transition_shuffle: Option<bool>,
) {
    let mut config = load_config();
    let mut changed = false;

    if let Some(s) = shuffle {
        config.shuffle = s;
        changed = true;
    }
    if let Some(i) = interval {
        config.shuffle_interval = i;
        changed = true;
    }
    if let Some(t) = transition_type {
        config.transition_type = t;
        changed = true;
    }
    if let Some(ts) = transition_shuffle {
        config.transition_shuffle = ts;
        changed = true;
    }

    if changed {
        save_config(&config);
        println!("{}", serde_json::to_string(&config).unwrap());
    }
}
