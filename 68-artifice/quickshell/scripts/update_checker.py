import subprocess
import json
import sys
import shutil

def get_native_updates():
    try:
        output = subprocess.check_output(["checkupdates"], stderr=subprocess.DEVNULL).decode("utf-8")
        updates = []
        for line in output.splitlines():
            if not line: continue
            parts = line.split()
            if len(parts) >= 4:
                updates.append({
                    "name": parts[0],
                    "old_ver": parts[1],
                    "new_ver": parts[3],
                    "repo": "Native"
                })
        return updates
    except subprocess.CalledProcessError:
        return []
    except FileNotFoundError:
        return []

def get_aur_updates():
    try:
        if not shutil.which("yay"):
            return []
        output = subprocess.check_output(["yay", "-Qu"], stderr=subprocess.DEVNULL).decode("utf-8")
        updates = []
        for line in output.splitlines():
            if not line: continue
            parts = line.split()
            if len(parts) >= 4:
                updates.append({
                    "name": parts[0],
                    "old_ver": parts[1],
                    "new_ver": parts[3],
                    "repo": "AUR"
                })
        return updates
    except subprocess.CalledProcessError:
        return []
    except FileNotFoundError:
        return []

def main():
    if len(sys.argv) > 1:
        cmd = sys.argv[1]
        if cmd == "check":
            native = get_native_updates()
            aur = get_aur_updates()
            all_updates = native + aur
            print(json.dumps(all_updates))
        elif cmd == "update":
            packages = sys.argv[2:]
            if not packages:
                subprocess.call(["launch-floating-terminal-with-presentation.sh", "yay", "--noconfirm"])
            else:
                subprocess.call(["launch-floating-terminal-with-presentation.sh", "yay", "-S", "--noconfirm"] + packages)
    else:
        print(json.dumps([]))

if __name__ == "__main__":
    main()
