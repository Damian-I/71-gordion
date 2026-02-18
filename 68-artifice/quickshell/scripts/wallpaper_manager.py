import sys
import os
import json
import argparse
import subprocess
import hashlib
from pathlib import Path

CONFIG_DIR = Path.home() / ".local/share/quickshell"
WALLPAPER_CONFIG = CONFIG_DIR / "wallpaper.json"
WALLPAPER_DIR = Path.home() / "Pictures/Wallpapers"
CACHE_DIR = Path.home() / ".cache/quickshell/themes"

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
    if isinstance(current, str) and current and Path(current).exists():
        return current
    wallpapers = list_wallpapers()
    if wallpapers:
        return wallpapers[0]
    return ""

def get_cache_path(image_path):
    if not CACHE_DIR.exists():
        CACHE_DIR.mkdir(parents=True, exist_ok=True)
    path_hash = hashlib.md5(str(image_path).encode()).hexdigest()
    return CACHE_DIR / f"{path_hash}.json"

def generate_theme(path):
    # Write to theme/theme_colors.json inside quickshell config
    config_dir = Path.home() / ".config/quickshell"
    target_path = config_dir / "theme" / "theme_colors.json"

    print(f"Generating theme from {path}...")
    try:
        try:
            result = subprocess.run(["matugen", "image", path, "--json", "hex"], capture_output=True, text=True, check=True)
        except subprocess.CalledProcessError as e:
            help_out = subprocess.run(["matugen", "--help"], capture_output=True, text=True).stdout
            raise Exception(f"Matugen failed with code {e.returncode}. Stderr: {e.stderr}. Help: {help_out}")
        data = json.loads(result.stdout)
        colors_data = data.get("colors", {})

        def get_color(name, default):
            entry = colors_data.get(name)
            if isinstance(entry, dict):
                return entry.get("dark", entry.get("default", entry.get("light", default)))
            return default

        theme_colors = {
            "background": get_color("background", "#1e1e2e"),
            "textOnBackground": get_color("on_background", "#cdd6f4"),
            "surface": get_color("surface", "#313244"),
            "textOnSurface": get_color("on_surface", "#cdd6f4"),
            "surfaceVariant": get_color("surface_variant", "#45475a"),
            "textOnSurfaceVariant": get_color("on_surface_variant", "#cdd6f4"),
            "primary": get_color("primary", "#89b4fa"),
            "textOnPrimary": get_color("on_primary", "#1e1e2e"),
            "secondary": get_color("secondary", "#a6adc8"),
            "textOnSecondary": get_color("on_secondary", "#1e1e2e"),
            "errorColor": get_color("error", "#f38ba8"),
            "textOnError": get_color("on_error", "#1e1e2e"),
            "outline": get_color("outline", "#313244"),
            "shadow": get_color("shadow", "#000000")
        }

        target_path.parent.mkdir(parents=True, exist_ok=True)
        with open(target_path, "w") as f:
            json.dump(theme_colors, f)

        # Cache for future use
        cache_path = get_cache_path(path)
        with open(cache_path, "w") as f:
            json.dump(theme_colors, f)

        print("Theme generated and saved successfully.")

    except Exception as e:
        print(f"Error generating theme: {e}", file=sys.stderr)

def set_wallpaper(path):
    if not Path(path).exists():
        return False
    config = load_config()
    config["current_wallpaper"] = path
    save_config(config)
    print(f"Wallpaper set to: {path}")
    generate_theme(path)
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

    subparsers.add_parser("generate-theme")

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
    elif args.command == "generate-theme":
        current = get_current_wallpaper()
        if current:
            generate_theme(current)
        else:
            print("No wallpaper set.", file=sys.stderr)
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
