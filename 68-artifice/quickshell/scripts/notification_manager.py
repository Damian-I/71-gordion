import sys
import json
import os
import argparse
from datetime import datetime

from typing import List, Dict, Any, cast

DATA_DIR = os.path.expanduser("~/.local/share/quickshell")
DATA_FILE = os.path.join(DATA_DIR, "notifications.json")
IMG_DIR = os.path.join(DATA_DIR, "notification_images")

def ensure_dirs():
    if not os.path.exists(DATA_DIR):
        os.makedirs(DATA_DIR)
    if not os.path.exists(IMG_DIR):
        os.makedirs(IMG_DIR)
    if not os.path.exists(DATA_FILE):
        with open(DATA_FILE, 'w') as f:
            json.dump([], f)

def load_notifications():
    ensure_dirs()
    try:
        if not os.path.exists(DATA_FILE):
             print(json.dumps([]))
             return

        with open(DATA_FILE, 'r') as f:
            content = f.read().strip()
            if not content:
                print(json.dumps([]))
                return
            
            # Verify valid JSON before outputting
            data = json.loads(content) 
            print(json.dumps(data))
    except Exception as e:
        # Fallback to empty list on any error
        print(json.dumps([]))

def save_notification(args):
    ensure_dirs()
    
    # Create notification object
    notif = {
        "id": args.id,
        "appName": args.app_name,
        "summary": args.summary,
        "body": args.body,
        "timestamp": int(datetime.now().timestamp() * 1000),
        "imagePath": args.image_path if args.image_path else None,
        "read": False
    }
    
    data: List[Dict[str, Any]] = []
    try:
        with open(DATA_FILE, 'r') as f:
            loaded = json.load(f)
            if isinstance(loaded, list):
                data = cast(List[Dict[str, Any]], loaded)
    except:
        pass
        
    # Prepend
    data.insert(0, notif)
    
    # Limit history
    while len(data) > 50:
        data.pop()
    
    with open(DATA_FILE, 'w') as f:
        json.dump(data, f, indent=2)
    
    print("Saved")

def dump_notifications(args):
    ensure_dirs()
    try:
        data = json.loads(args.data)
        with open(DATA_FILE, 'w') as f:
            json.dump(data, f, indent=2)
        print("Dumped")
    except Exception as e:
        print(f"Error dumping: {e}")

def copy_notifications(args):
    try:
        import subprocess
        data = args.text
        if not data:
            print("No text to copy")
            return
            
        subprocess.run(["wl-copy"], input=data.encode('utf-8'))
        print("Copied to clipboard")
    except Exception as e:
        print(f"Error copying: {e}")

def mark_read(args):
    ensure_dirs()
    try:
        with open(DATA_FILE, 'r') as f:
            data = json.load(f)
            
        target_id = None
        # Handle string/int mismatch by trying both if needed, but arg is string from parser
        try:
            target_id = int(args.id)
        except:
            target_id = args.id
            
        found = False
        for n in data:
            if n.get('id') == target_id or str(n.get('id')) == str(target_id):
                n['read'] = not n.get('read', False) # Toggle
                found = True
                break
        
        if found:
            with open(DATA_FILE, 'w') as f:
                json.dump(data, f, indent=2)
            print("Marked read/unread")
        else:
            print("Notification not found")
            
    except Exception as e:
        print(f"Error marking read: {e}")

def delete_notification(args):
    ensure_dirs()
    try:
        with open(DATA_FILE, 'r') as f:
            data = json.load(f)
            
        target_id = None
        try:
            target_id = int(args.id)
        except:
            target_id = args.id
            
        new_data = [n for n in data if str(n.get('id')) != str(target_id)]
        
        with open(DATA_FILE, 'w') as f:
            json.dump(new_data, f, indent=2)
        print("Deleted")
            
    except Exception as e:
        print(f"Error deleting: {e}")

def clear_notifications():
    ensure_dirs()
    try:
        with open(DATA_FILE, 'w') as f:
            json.dump([], f)
        print("Cleared")
    except Exception as e:
        print(f"Error clearing: {e}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    subparsers = parser.add_subparsers(dest="command")
    
    load_parser = subparsers.add_parser("load")
    
    save_parser = subparsers.add_parser("save")
    save_parser.add_argument("--id", help="Notification ID")
    save_parser.add_argument("--app-name", help="App Name")
    save_parser.add_argument("--summary", help="Summary")
    save_parser.add_argument("--body", help="Body")
    save_parser.add_argument("--image-path", help="Image Path")
    
    dump_parser = subparsers.add_parser("dump")
    dump_parser.add_argument("--data", help="JSON string of all notifications")
    
    copy_parser = subparsers.add_parser("copy")
    copy_parser.add_argument("--text", help="Text to copy")
    
    mark_read_parser = subparsers.add_parser("mark_read")
    mark_read_parser.add_argument("--id", help="Notification ID")
    
    delete_parser = subparsers.add_parser("delete")
    delete_parser.add_argument("--id", help="Notification ID")
    
    clear_parser = subparsers.add_parser("clear")
    
    args = parser.parse_args()
    
    if args.command == "load":
        load_notifications()
    elif args.command == "save":
        save_notification(args)
    elif args.command == "dump":
        dump_notifications(args)
    
    elif args.command == "mark_read":
        mark_read(args)
    elif args.command == "delete":
        delete_notification(args)
    elif args.command == "clear":
        clear_notifications()
    elif args.command == "copy":
        copy_notifications(args)
