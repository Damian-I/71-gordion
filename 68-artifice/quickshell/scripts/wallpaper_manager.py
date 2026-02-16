import sys
import os
import json
import argparse
from pathlib import Path

CONFIG_DIR = Path.home() / ".local/share/quickshell"
WALLPAPER_CONFIG = CONFIG_DIR / "wallpaper.json"
WALLPAPER_DIR = Path.home() / "Pictures/Wallpapers"

def ensure_config():
    if not CONFIG_DIR.exists():
        CONFIG_DIR.mkdir(parents=True, exist_ok=True)
    if not WALLPAPER_CONFIG.exists():
        save_config({"current_wallpaper": ""})

def load_config():
    ensure_config()
    try:
        with open(WALLPAPER_CONFIG, "r") as f:
            return json.load(f)
    except json.JSONDecodeError:
        return {"current_wallpaper": ""}

def save_config(config):
    with open(WALLPAPER_CONFIG, "w") as f:
        json.dump(config, f, indent=4)

def list_wallpapers():
    if not WALLPAPER_DIR.exists():
        return []
    
    extensions = {".jpg", ".jpeg", ".png", ".webp"}
    wallpapers = []
    
    for file in WALLPAPER_DIR.iterdir():
        if file.is_file() and file.suffix.lower() in extensions:
            wallpapers.append(str(file))
            
    return sorted(wallpapers)

def get_current_wallpaper():
    config = load_config()
    current = config.get("current_wallpaper", "")
    if current and Path(current).exists():
        return current
    
    # Fallback to first available if not set or missing
    wallpapers = list_wallpapers()
    if wallpapers:
        return wallpapers[0]
    return ""

def set_wallpaper(path):
    if not Path(path).exists():
        return False
    
    config = load_config()
    config["current_wallpaper"] = path
    save_config(config)
    print(f"Wallpaper set to: {path}")
    return True

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    subparsers = parser.add_subparsers(dest="command")

    subparsers.add_parser("list")
    subparsers.add_parser("get")
    
    set_parser = subparsers.add_parser("set")
    set_parser.add_argument("path", help="Path to the wallpaper image")

    args = parser.parse_args()

    if args.command == "list":
        print(json.dumps(list_wallpapers()))
    elif args.command == "get":
        print(get_current_wallpaper())
    elif args.command == "set":
        if set_wallpaper(args.path):
            sys.exit(0)
        else:
            print(f"Error: File not found: {args.path}", file=sys.stderr)
            sys.exit(1)
    else:
        parser.print_help()
