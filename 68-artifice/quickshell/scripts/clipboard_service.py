import sys
import shlex
import json
import os
import argparse
import subprocess
from datetime import datetime

DATA_DIR = os.path.expanduser("~/.local/share/quickshell")
DATA_FILE = os.path.join(DATA_DIR, "clipboard.json")
IMG_DIR = os.path.join(DATA_DIR, "clipboard_images")

def ensure_dirs():
    if not os.path.exists(DATA_DIR):
        os.makedirs(DATA_DIR)
    if not os.path.exists(IMG_DIR):
        os.makedirs(IMG_DIR)
    if not os.path.exists(DATA_FILE):
        with open(DATA_FILE, 'w') as f:
            json.dump([], f)

def get_history():
    ensure_dirs()
    try:
        if not os.path.exists(DATA_FILE): return []
        with open(DATA_FILE, 'r') as f:
            content = f.read()
            if not content: return []
            return json.loads(content)
    except Exception as e:
        sys.stderr.write(f"Error reading history: {e}\n")
        return []

def save_history(history):
    ensure_dirs()
    try:
        with open(DATA_FILE, 'w') as f:
            json.dump(history, f, indent=2)
    except Exception as e:
        sys.stderr.write(f"Error saving history: {e}\n")

LOG_FILE = os.path.join(DATA_DIR, "service.log")

def log(msg):
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with open(LOG_FILE, "a") as f:
        f.write(f"[{timestamp}] {msg}\n")
    sys.stderr.write(f"{msg}\n")

def handle_change():
    """Triggered by wl-paste --watch. Detects type and saves content."""
    try:
        log("Clipboard change detected")
        
        # Get available types
        result = subprocess.run(["wl-paste", "--list-types"], capture_output=True, text=True, timeout=2)
        if result.returncode != 0:
            log(f"wl-paste --list-types failed with code {result.returncode}")
            return
            
        mimetypes = result.stdout.splitlines()
        log(f"MIME types: {mimetypes}")
        
        history = get_history()
        
        # Priority: Image > Text
        image_type = next((t for t in mimetypes if t.startswith("image/")), None)
        if image_type:
            log(f"Image match found: {image_type}")
            
            # Stabilization delay: wait for screenshot tool to finish writing
            import time
            time.sleep(1.0)
            
            timestamp = int(datetime.now().timestamp() * 1000)
            
            # --- Smart Screenshot Detection ---
            # Checks ~/Pictures/Screenshots for recent files matching Hyprland patterns
            screenshot_dir = os.path.expanduser("~/Pictures/Screenshots")
            detected_file = None
            
            if os.path.exists(screenshot_dir):
                try:
                    now = time.time()
                    files = os.listdir(screenshot_dir)
                    # Filter for shot- or satty- patterns and recent mod time
                    potential_files = []
                    for f_name in files:
                        if f_name.startswith("shot-") or f_name.startswith("satty-"):
                            f_path = os.path.join(screenshot_dir, f_name)
                            mtime = os.path.getmtime(f_path)
                            # If file was modified within last 10 seconds
                            if now - mtime < 10:
                                potential_files.append((f_path, mtime))
                    
                    if potential_files:
                        # Pick the most recent one
                        potential_files.sort(key=lambda x: x[1], reverse=True)
                        detected_file = potential_files[0][0]
                        log(f"Smart Detection: Found matching screenshot file: {detected_file}")
                except Exception as e:
                    log(f"Error during smart detection: {e}")

            if detected_file:
                # Use existing file directly (Zero-Copy)
                entry = {
                    "id": str(timestamp),
                    "type": "image",
                    "imagePath": detected_file,
                    "timestamp": timestamp
                }
                if isinstance(history, list):
                    history.insert(0, entry)
                    # No cap on history length
                    save_history(history)
                log(f"Saved image via Smart Detection: {detected_file}")
                print(f"Saved image: {detected_file}")
            else:
                # Fallback to wl-paste capture
                image_filename = f"clipboard_{timestamp}.png"
                image_path = os.path.join(IMG_DIR, image_filename)
                capture_type = "image/png" if "image/png" in mimetypes else image_type
                log(f"No smart match found. Capturing image as {capture_type} to {image_path}")
                
                try:
                    with open(image_path, 'wb') as f:
                        # High timeout for fallback capture
                        proc = subprocess.run(["wl-paste", "--type", capture_type], stdout=f, timeout=30)
                    
                    if proc.returncode == 0 and os.path.exists(image_path) and os.path.getsize(image_path) > 0:
                        entry = {
                            "id": str(timestamp),
                            "type": "image",
                            "imagePath": image_path,
                            "timestamp": timestamp
                        }
                        if isinstance(history, list):
                            history.insert(0, entry)
                            # No cap on history length
                            save_history(history)
                        log(f"Saved image via Fallback: {image_path} ({os.path.getsize(image_path)} bytes)")
                        print(f"Saved image: {image_path}")
                    else:
                        log(f"Image capture failed or empty: returncode {proc.returncode}")
                        if os.path.exists(image_path):
                            try: os.remove(image_path)
                            except: pass
                except Exception as e:
                    log(f"Exception during fallback image capture: {e}")
                    if os.path.exists(image_path):
                        try: os.remove(image_path)
                        except: pass
                
        elif any(t.startswith("text/") or t == "UTF8_STRING" or t == "STRING" for t in mimetypes):
            log("Text match found")
            text_result = subprocess.run(["wl-paste", "--no-newline"], capture_output=True, text=True, timeout=10)
            text = text_result.stdout.strip()
            
            if not text:
                log("Text was empty, skipping")
                return
            
            # Deduplicate against last entry
            if isinstance(history, list) and history and history[0].get("type") == "text" and history[0].get("text") == text:
                log("Duplicate text, skipping")
                return

            timestamp = int(datetime.now().timestamp() * 1000)
            entry = {
                "id": str(timestamp),
                "type": "text",
                "text": text,
                "timestamp": timestamp
            }
            
            if isinstance(history, list):
                history.insert(0, entry)
                # No cap on history length
                save_history(history)
                
            display_text = text[:30] if isinstance(text, str) and len(text) > 30 else text
            log(f"Saved text: {display_text}...")
            print(f"Saved text: {display_text}...")
        else:
            log("No supported MIME types found")
            
    except Exception as e:
        log(f"Error in handle_change: {e}")
        sys.stderr.write(f"Error handling change: {e}\n")

def load_history_cmd():
    print(json.dumps(get_history()))

def copy_cmd(args):
    entry_id = args.id
    history = get_history()
    entry = next((item for item in history if str(item.get("id")) == entry_id), None)
    
    if not entry:
        sys.stderr.write("Entry not found\n")
        return
        
    try:
        if entry.get("type") == "image":
            path = entry.get("imagePath")
            if isinstance(path, str) and os.path.exists(path):
                log(f"Copying image from {path} (foreground)")
                # Use --foreground to hold the clipboard
                safe_path = shlex.quote(path)
                cmd = f"wl-copy --foreground --type image/png < {safe_path}"
                
                # This will BLOCK until clipboard is lost
                result = subprocess.run(cmd, shell=True)
                
                if result.returncode == 0:
                    log("wl-copy lost clipboard ownership (normal exit)")
                else:
                    log(f"wl-copy failed with code {result.returncode}")
            else:
                log(f"Image path missing: {path}")
                sys.stderr.write("Image path not found\n")
        else:
            text = entry.get("text")
            if isinstance(text, str):
                subprocess.run(["wl-copy"], input=text.encode('utf-8'))
                print("Copied text")
    except Exception as e:
        sys.stderr.write(f"Error copying: {e}\n")

def clear_cmd():
    history = get_history()
    # Keep only pinned items
    new_history = [item for item in history if item.get("pinned")]
    
    # Identify items being removed
    removed_items = [item for item in history if not item.get("pinned")]
    for item in removed_items:
        if item.get("type") == "image":
            path = item.get("imagePath")
            if isinstance(path, str) and path.startswith(IMG_DIR) and os.path.exists(path):
                try: os.remove(path)
                except: pass
                
    save_history(new_history)
    print(f"Cleared history (preserved {len(new_history)} pinned items)")

def delete_cmd(args):
    entry_id = args.id
    history = get_history()
    
    # Check if we are trying to delete a pinned item
    entry = next((item for item in history if str(item.get("id")) == entry_id), None)
    if entry and entry.get("pinned"):
        sys.stderr.write("Cannot delete pinned item\n")
        return

    new_history = [item for item in history if str(item.get("id")) != entry_id]
    
    # Check if we removed an image
    removed = next((item for item in history if str(item.get("id")) == entry_id), None)
    if removed and removed.get("type") == "image":
        path = removed.get("imagePath")
        if isinstance(path, str) and os.path.exists(path):
            # ONLY delete if it's in our internal IMG_DIR
            # We don't want to delete the user's original screenshots!
            if path.startswith(IMG_DIR):
                try: os.remove(path)
                except: pass
            
    save_history(new_history)
    log(f"Deleted entry {entry_id}")
    print(f"Deleted entry {entry_id}")

def pin_cmd(args):
    entry_id = args.id
    history = get_history()
    
    found = False
    for item in history:
        if str(item.get("id")) == entry_id:
            item["pinned"] = not item.get("pinned", False)
            found = True
            log(f"Toggled pin for {entry_id}: {item['pinned']}")
            print(f"Pinned: {item['pinned']}")
            break
            
    if found:
        save_history(history)
    else:
        sys.stderr.write("Entry not found\n")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    subparsers = parser.add_subparsers(dest="command")
    
    subparsers.add_parser("handle-change")
    subparsers.add_parser("load")
    subparsers.add_parser("clear")
    
    copy_parser = subparsers.add_parser("copy")
    copy_parser.add_argument("--id", required=True)
    
    delete_parser = subparsers.add_parser("delete")
    delete_parser.add_argument("--id", required=True)
    
    pin_parser = subparsers.add_parser("pin")
    pin_parser.add_argument("--id", required=True)
    
    args = parser.parse_args()
    
    if args.command == "handle-change":
        handle_change()
    elif args.command == "load":
        load_history_cmd()
    elif args.command == "clear":
        clear_cmd()
    elif args.command == "copy":
        copy_cmd(args)
    elif args.command == "delete":
        delete_cmd(args)
    elif args.command == "pin":
        pin_cmd(args)
