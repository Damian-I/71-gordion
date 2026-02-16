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
    defaults = {
        "current_wallpaper": "",
        "shuffle": False,
        "shuffle_interval": 15
    }
    try:
        if WALLPAPER_CONFIG.exists():
            with open(WALLPAPER_CONFIG, "r") as f:
                data = json.load(f)
                # Merge with defaults to ensure all keys exist
                if isinstance(data, dict):
                    defaults.update(data)
                    return defaults
    except (json.JSONDecodeError, OSError):
        pass
    
    return defaults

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
    # Ensure current is a string before passing to Path
    if isinstance(current, str) and current and Path(current).exists():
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

    config_parser = subparsers.add_parser("config")
    config_parser.add_argument("--get", action="store_true", help="Get full configuration")
    config_parser.add_argument("--set-shuffle", type=str, choices=["true", "false"], help="Enable/disable shuffle")
    config_parser.add_argument("--set-interval", type=int, help="Shuffle interval in minutes")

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
    elif args.command == "config":
        if args.get:
            print(json.dumps(load_config()))
        else:
            current_config = load_config()
            changed = False
            if args.set_shuffle:
                current_config["shuffle"] = (args.set_shuffle == "true")
                changed = True
            if args.set_interval:
                current_config["shuffle_interval"] = args.set_interval
                changed = True
            
            if changed:
                save_config(current_config)
                print(json.dumps(current_config))
    else:
        parser.print_help()
