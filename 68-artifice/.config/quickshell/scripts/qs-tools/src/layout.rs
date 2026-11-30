use std::process::Command;

pub fn get_layout() -> String {
    let output = Command::new("hyprctl")
        .args(["getoption", "general:layout"])
        .output();

    if let Ok(out) = output {
        let stdout = String::from_utf8_lossy(&out.stdout);
        for line in stdout.lines() {
            if line.starts_with("str:") {
                return line.trim_start_matches("str:").trim().to_string();
            }
        }
    }
    "dwindle".to_string()
}

pub fn toggle_layout() {
    let current = get_layout();
    let next = if current == "scrolling" { "dwindle" } else { "scrolling" };
    
    let eval_cmd = format!("hl.config({{ general = {{ layout = '{}' }} }})", next);
    let _ = Command::new("hyprctl")
        .args(["eval", &eval_cmd])
        .status();
}

pub fn handle_scroll(direction: &str) {
    let current = get_layout();

    let eval_cmd = if current == "scrolling" {
        if direction == "next" {
            "hl.dispatch(hl.dsp.layout('move +col'))"
        } else {
            "hl.dispatch(hl.dsp.layout('move -col'))"
        }
    } else {
        if direction == "next" {
            "hl.dispatch(hl.dsp.focus({ workspace = 'e+1' }))"
        } else {
            "hl.dispatch(hl.dsp.focus({ workspace = 'e-1' }))"
        }
    };

    let _ = Command::new("hyprctl")
        .args(["eval", eval_cmd])
        .status();
}
