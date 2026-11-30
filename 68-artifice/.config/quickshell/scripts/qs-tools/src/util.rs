use std::fs;
use std::path::PathBuf;

/// Returns ~/.local/share/quickshell, creating it if needed.
pub fn data_dir() -> PathBuf {
    let dir = dirs::data_local_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join("quickshell");
    fs::create_dir_all(&dir).ok();
    dir
}

/// Returns ~/.config/quickshell
pub fn config_dir() -> PathBuf {
    dirs::config_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join("quickshell")
}

/// Returns ~/.cache/quickshell, creating it if needed.
pub fn cache_dir() -> PathBuf {
    let dir = dirs::cache_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join("quickshell");
    fs::create_dir_all(&dir).ok();
    dir
}

/// Read a JSON file, returning a default value if it fails.
pub fn read_json<T: serde::de::DeserializeOwned>(path: &PathBuf) -> Option<T> {
    let content = fs::read_to_string(path).ok()?;
    serde_json::from_str(&content).ok()
}

/// Write a value as JSON to a file.
pub fn write_json<T: serde::Serialize>(path: &PathBuf, value: &T) -> std::io::Result<()> {
    let json = serde_json::to_string_pretty(value)?;
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent)?;
    }
    fs::write(path, json)
}
