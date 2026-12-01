use std::fs;
use std::io::Write;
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

fn backup_path(path: &PathBuf) -> PathBuf {
    path.with_extension("json.bak")
}

/// Ok(None) = file doesn't exist; Err = exists but unreadable/corrupt/empty.
fn read_strict<T: serde::de::DeserializeOwned>(path: &PathBuf) -> Result<Option<T>, String> {
    let content = match fs::read_to_string(path) {
        Ok(c) => c,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(None),
        Err(e) => return Err(e.to_string()),
    };
    if content.trim().is_empty() {
        return Err("file is empty".into());
    }
    serde_json::from_str(&content).map(Some).map_err(|e| e.to_string())
}

/// Never silently turns a corrupt file into an empty value: the bad file is
/// moved aside and the last good backup is restored.
pub fn read_json_recovering<T: serde::de::DeserializeOwned + Default>(path: &PathBuf) -> T {
    match read_strict::<T>(path) {
        Ok(Some(v)) => v,
        Ok(None) => T::default(),
        Err(e) => {
            eprintln!("{}: unreadable ({}), recovering from backup", path.display(), e);
            let quarantine = path.with_extension(format!(
                "json.corrupt-{}",
                std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .map(|d| d.as_secs())
                    .unwrap_or(0)
            ));
            let _ = fs::rename(path, quarantine);
            match read_strict::<T>(&backup_path(path)) {
                Ok(Some(v)) => v,
                _ => T::default(),
            }
        }
    }
}

/// Write a value as JSON atomically (temp file + rename), keeping the previous version as .bak.
pub fn write_json<T: serde::Serialize>(path: &PathBuf, value: &T) -> std::io::Result<()> {
    let json = serde_json::to_string_pretty(value)?;
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent)?;
    }
    let tmp = path.with_extension(format!("json.tmp.{}", std::process::id()));
    {
        let mut f = fs::File::create(&tmp)?;
        f.write_all(json.as_bytes())?;
        f.sync_all()?;
    }
    if fs::metadata(path).map(|m| m.len() > 2).unwrap_or(false) {
        let _ = fs::copy(path, backup_path(path));
    }
    fs::rename(&tmp, path)
}
