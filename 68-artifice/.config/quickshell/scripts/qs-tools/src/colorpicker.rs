use std::process::Command;

pub fn copy_color(value: &str) {
    // 1. Copy value to clipboard via wl-copy (spawn detached so it serves Wayland clipboard)
    let copy_res = Command::new("wl-copy")
        .arg(value)
        .spawn();

    if let Err(e) = copy_res {
        eprintln!("[ColorPicker] Error copying to clipboard with wl-copy: {}", e);
    }

    // 2. Dispatch desktop notification via notify-send if available
    let notif_res = Command::new("notify-send")
        .args([
            "-a",
            "qs-colorpicker",
            "-i",
            "color-select",
            "Color Copied",
            value,
        ])
        .spawn();

    if let Err(e) = notif_res {
        eprintln!("[ColorPicker] Error sending notification: {}", e);
    }
}
