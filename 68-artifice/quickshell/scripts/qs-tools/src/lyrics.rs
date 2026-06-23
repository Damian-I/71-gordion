use std::fs;
use std::process::Command;
use md5::{Md5, Digest};
use serde::{Serialize, Deserialize};
use crate::util;

#[derive(Serialize, Deserialize, Clone)]
#[serde(rename_all = "camelCase")]
pub struct LyricData {
    #[serde(default)]
    pub id: Option<u64>,
    #[serde(default)]
    pub name: Option<String>,
    #[serde(default)]
    pub artist_name: Option<String>,
    #[serde(default)]
    pub album_name: Option<String>,
    #[serde(default)]
    pub duration: Option<f64>,
    #[serde(default)]
    pub instrumental: Option<bool>,
    #[serde(default)]
    pub plain_lyrics: Option<String>,
    #[serde(default)]
    pub synced_lyrics: Option<String>,
    #[serde(default)]
    pub error: Option<String>,
}

pub fn run_get_lyrics(artist: &str, title: &str) {
    let key = format!("{} - {}", artist.to_lowercase().trim(), title.to_lowercase().trim());
    let mut hasher = Md5::new();
    hasher.update(key.as_bytes());
    let hash_hex = format!("{:x}", hasher.finalize());

    let cache_dir = util::cache_dir().join("lyrics");
    fs::create_dir_all(&cache_dir).ok();
    let cache_path = cache_dir.join(format!("{}.json", hash_hex));

    // Try reading from cache
    if cache_path.exists() {
        if let Some(cached) = util::read_json::<LyricData>(&cache_path) {
            println!("{}", serde_json::to_string(&cached).unwrap());
            return;
        }
    }

    // Call LRCLIB API using curl
    let output = Command::new("curl")
        .arg("-s")
        .arg("-G")
        .arg("https://lrclib.net/api/get")
        .arg("--data-urlencode")
        .arg(format!("artist_name={}", artist))
        .arg("--data-urlencode")
        .arg(format!("track_name={}", title))
        .output();

    match output {
        Ok(out) if out.status.success() => {
            let res_text = String::from_utf8_lossy(&out.stdout);
            if let Ok(mut lyric_data) = serde_json::from_str::<LyricData>(&res_text) {
                // Successfully parsed lyrics response
                util::write_json(&cache_path, &lyric_data).ok();
                println!("{}", res_text.trim());
            } else {
                // If it was not parsed (e.g. 404/not found), cache empty lyrics/error
                let lyric_data = LyricData {
                    id: None,
                    name: Some(title.to_string()),
                    artist_name: Some(artist.to_string()),
                    album_name: None,
                    duration: None,
                    instrumental: Some(false),
                    plain_lyrics: None,
                    synced_lyrics: None,
                    error: Some("Not Found".to_string()),
                };
                util::write_json(&cache_path, &lyric_data).ok();
                println!("{}", serde_json::to_string(&lyric_data).unwrap());
            }
        }
        _ => {
            // Network request failed, don't write to cache but output error so service knows
            let lyric_data = LyricData {
                id: None,
                name: Some(title.to_string()),
                artist_name: Some(artist.to_string()),
                album_name: None,
                duration: None,
                instrumental: Some(false),
                plain_lyrics: None,
                synced_lyrics: None,
                error: Some("Network Error".to_string()),
            };
            println!("{}", serde_json::to_string(&lyric_data).unwrap());
        }
    }
}
