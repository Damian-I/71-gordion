import sys
import json
import os
import argparse
from datetime import datetime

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
        with open(DATA_FILE, 'r') as f:
            print(f.read())
    except Exception as e:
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
        "imagePath": args.image_path if args.image_path else None
    }
    
    try:
        with open(DATA_FILE, 'r') as f:
            data = json.load(f)
            if not isinstance(data, list):
                data = []
    except:
        data = []
        
    # Prepend
    data.insert(0, notif)
    
    # Limit to 50
    data = data[:50]
    
    with open(DATA_FILE, 'w') as f:
        json.dump(data, f, indent=2)
    
    print("Saved")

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
    
    args = parser.parse_args()
    
    if args.command == "load":
        load_notifications()
    elif args.command == "save":
        save_notification(args)
