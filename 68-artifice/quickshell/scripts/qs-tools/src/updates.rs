use serde::Serialize;
use std::process::Command;

#[derive(Serialize)]
struct Update {
    name: String,
    old_ver: String,
    new_ver: String,
    repo: String,
}

fn parse_updates(output: &str, repo: &str) -> Vec<Update> {
    output
        .lines()
        .filter(|l| !l.is_empty())
        .filter_map(|line| {
            let parts: Vec<&str> = line.split_whitespace().collect();
            if parts.len() >= 4 {
                Some(Update {
                    name: parts[0].to_string(),
                    old_ver: parts[1].to_string(),
                    new_ver: parts[3].to_string(),
                    repo: repo.to_string(),
                })
            } else {
                None
            }
        })
        .collect()
}

pub fn run_check() {
    let mut all_updates = Vec::new();

    // Native updates via checkupdates
    if let Ok(output) = Command::new("checkupdates")
        .stderr(std::process::Stdio::null())
        .output()
    {
        if output.status.success() {
            let text = String::from_utf8_lossy(&output.stdout);
            all_updates.extend(parse_updates(&text, "Native"));
        }
    }

    // AUR updates via yay
    if which_exists("yay") {
        if let Ok(output) = Command::new("yay")
            .arg("-Qu")
            .stderr(std::process::Stdio::null())
            .output()
        {
            if output.status.success() {
                let text = String::from_utf8_lossy(&output.stdout);
                all_updates.extend(parse_updates(&text, "AUR"));
            }
        }
    }

    println!("{}", serde_json::to_string(&all_updates).unwrap());
}

pub fn run_update(packages: &[String]) {
    if packages.is_empty() {
        Command::new("launch-floating-terminal-with-presentation.sh")
            .args(["yay", "--noconfirm"])
            .status()
            .ok();
    } else {
        let mut args = vec!["yay", "-S", "--noconfirm"];
        let pkg_refs: Vec<&str> = packages.iter().map(|s| s.as_str()).collect();
        args.extend(pkg_refs);
        Command::new("launch-floating-terminal-with-presentation.sh")
            .args(&args)
            .status()
            .ok();
    }
}

fn which_exists(cmd: &str) -> bool {
    Command::new("which")
        .arg(cmd)
        .stdout(std::process::Stdio::null())
        .stderr(std::process::Stdio::null())
        .status()
        .map(|s| s.success())
        .unwrap_or(false)
}
