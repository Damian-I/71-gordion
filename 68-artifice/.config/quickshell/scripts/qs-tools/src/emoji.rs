use std::fs;
use std::io::{BufRead, BufReader};
use std::path::PathBuf;
use std::process::Command;

fn cache_dir() -> PathBuf {
    let dir = dirs::cache_dir()
        .unwrap_or_else(|| PathBuf::from("/tmp"))
        .join("qs-tools");
    fs::create_dir_all(&dir).ok();
    dir
}

fn emoji_cache_path() -> PathBuf {
    cache_dir().join("emoji-test.txt")
}

fn parsed_cache_path() -> PathBuf {
    cache_dir().join("emojis.json")
}

const EMOJI_TEST_URL: &str =
    "https://unicode.org/Public/emoji/latest/emoji-test.txt";

/// Download the Unicode emoji-test.txt if not cached
fn ensure_emoji_data() -> Result<PathBuf, String> {
    let path = emoji_cache_path();
    if path.exists() {
        return Ok(path);
    }

    // Try curl first, then wget
    let status = Command::new("curl")
        .args(["-sL", "-o"])
        .arg(&path)
        .arg(EMOJI_TEST_URL)
        .status();

    match status {
        Ok(s) if s.success() => Ok(path),
        _ => {
            let status = Command::new("wget")
                .args(["-q", "-O"])
                .arg(&path)
                .arg(EMOJI_TEST_URL)
                .status()
                .map_err(|e| format!("Failed to download emoji data: {}", e))?;

            if status.success() {
                Ok(path)
            } else {
                Err("Failed to download emoji data".to_string())
            }
        }
    }
}

/// Parse emoji-test.txt into JSON array
fn parse_emoji_test(path: &PathBuf) -> Vec<serde_json::Value> {
    let file = fs::File::open(path).expect("Cannot open emoji-test.txt");
    let reader = BufReader::new(file);
    let mut emojis = Vec::new();

    for line in reader.lines() {
        let line = match line {
            Ok(l) => l,
            Err(_) => continue,
        };

        // Skip comments and empty lines
        if line.starts_with('#') || line.trim().is_empty() {
            continue;
        }

        // Only include fully-qualified emojis
        if !line.contains("; fully-qualified") {
            continue;
        }

        // Format: code points ; status # emoji E version name
        if let Some(hash_pos) = line.find('#') {
            let after_hash = &line[hash_pos + 1..].trim();
            // First token is the emoji character(s)
            let parts: Vec<&str> = after_hash.splitn(3, ' ').collect();
            if parts.len() >= 3 {
                let emoji = parts[0].trim();
                // parts[1] is the version like "E15.0"
                // parts[2..] is the name
                let name = parts[2..].join(" ").trim().to_lowercase();

                if !emoji.is_empty() && !name.is_empty() {
                    emojis.push(serde_json::json!({
                        "e": emoji,
                        "n": name
                    }));
                }
            }
        }
    }

    emojis
}

/// Build or load the cached JSON emoji list
fn get_emojis() -> Vec<serde_json::Value> {
    let parsed_path = parsed_cache_path();

    // Return cached parsed JSON if available
    if parsed_path.exists() {
        if let Ok(data) = fs::read_to_string(&parsed_path) {
            if let Ok(emojis) = serde_json::from_str::<Vec<serde_json::Value>>(&data) {
                return emojis;
            }
        }
    }

    // Download and parse
    let source_path = match ensure_emoji_data() {
        Ok(p) => p,
        Err(e) => {
            eprintln!("{}", e);
            return Vec::new();
        }
    };

    let emojis = parse_emoji_test(&source_path);

    // Cache the parsed result
    if let Ok(json) = serde_json::to_string(&emojis) {
        fs::write(&parsed_path, json).ok();
    }

    emojis
}

/// Search emojis by query and output matching results as JSON
pub fn run_search(query: &str) {
    let emojis = get_emojis();
    let query_lower = query.to_lowercase();
    let terms: Vec<&str> = query_lower.split_whitespace().collect();

    let results: Vec<&serde_json::Value> = emojis
        .iter()
        .filter(|e| {
            if let Some(name) = e["n"].as_str() {
                terms.iter().all(|t| name.contains(t))
            } else {
                false
            }
        })
        .take(50)
        .collect();

    println!("{}", serde_json::to_string(&results).unwrap_or_default());
}

/// List all emojis (for initial display)
pub fn run_list() {
    let emojis = get_emojis();
    println!("{}", serde_json::to_string(&emojis).unwrap_or_default());
}

/// Force re-download of emoji data
pub fn run_update() {
    // Remove cached files
    fs::remove_file(emoji_cache_path()).ok();
    fs::remove_file(parsed_cache_path()).ok();

    match ensure_emoji_data() {
        Ok(path) => {
            let emojis = parse_emoji_test(&path);
            if let Ok(json) = serde_json::to_string(&emojis) {
                fs::write(parsed_cache_path(), json).ok();
            }
            println!("{{\"status\":\"ok\",\"count\":{}}}", emojis.len());
        }
        Err(e) => {
            println!("{{\"status\":\"error\",\"message\":\"{}\"}}", e);
        }
    }
}
