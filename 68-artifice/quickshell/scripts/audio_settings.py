import json
import os
import sys

CONFIG_DIR = os.path.expanduser("~/.local/share/quickshell")
CONFIG_PATH = os.path.join(CONFIG_DIR, "audio_settings.json")

def load_settings():
    if not os.path.exists(CONFIG_PATH):
        return {"hidden": []}
    try:
        with open(CONFIG_PATH, 'r') as f:
            return json.load(f)
    except:
        return {"hidden": []}

def save_settings(settings):
    os.makedirs(CONFIG_DIR, exist_ok=True)
    with open(CONFIG_PATH, 'w') as f:
        json.dump(settings, f)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(json.dumps(load_settings()))
        sys.exit(0)

    cmd = sys.argv[1]
    settings = load_settings()

    if cmd == "hide" and len(sys.argv) > 2:
        name = sys.argv[2]
        if name not in settings["hidden"]:
            settings["hidden"].append(name)
            save_settings(settings)
    elif cmd == "unhide" and len(sys.argv) > 2:
        name = sys.argv[2]
        if name in settings["hidden"]:
            settings["hidden"].remove(name)
            save_settings(settings)
    
    print(json.dumps(settings))
