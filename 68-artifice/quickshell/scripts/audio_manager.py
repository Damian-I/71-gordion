import subprocess
import json
import sys
import time

def run_pactl(args):
    try:
        result = subprocess.check_output(['pactl', '-f', 'json'] + args, stderr=subprocess.DEVNULL)
        return json.loads(result)
    except Exception as e:
        return []

def get_defaults():
    defaults = {}
    try:
        defaults['sink'] = subprocess.check_output(['pactl', 'get-default-sink'], stderr=subprocess.DEVNULL).decode().strip()
    except: defaults['sink'] = ""
    
    try:
        defaults['source'] = subprocess.check_output(['pactl', 'get-default-source'], stderr=subprocess.DEVNULL).decode().strip()
    except: defaults['source'] = ""
    return defaults

def get_audio_state():
    sinks = run_pactl(['list', 'sinks'])
    sources = run_pactl(['list', 'sources'])
    sink_inputs = run_pactl(['list', 'sink-inputs'])
    defaults = get_defaults()
    
    # Process Sinks (Outputs)
    processed_sinks = []
    for s in sinks:
        # Calculate volume percentage (avg of channels)
        vol_obj = s.get('volume', {})
        avg_vol = 0
        count = 0
        if isinstance(vol_obj, dict):
            for channel, data in vol_obj.items():
                if isinstance(data, dict) and 'value_percent' in data:
                    v_str = data['value_percent'].strip('%')
                    try:
                        avg_vol += int(v_str)
                        count += 1
                    except:
                        pass
        
        final_vol = int(avg_vol / count) if count > 0 else 0
        name = s.get('name')
        
        processed_sinks.append({
            'id': s.get('index'),
            'name': s.get('description') or name,
            'raw_name': name,
            'volume': final_vol,
            'mute': s.get('mute', False),
            'icon': '󰕾', # Default icon
            'isDefault': name == defaults['sink']
        })

    # Process Sources (Inputs)
    processed_sources = []
    for s in sources:
        # Filter out monitor sources (they are just outputs echoed back)
        if s.get('monitor_of_sink') != None: # In JSON null is None
            continue
            
        vol_obj = s.get('volume', {})
        avg_vol = 0
        count = 0
        if isinstance(vol_obj, dict):
            for channel, data in vol_obj.items():
                if isinstance(data, dict) and 'value_percent' in data:
                    v_str = data['value_percent'].strip('%')
                    try:
                        avg_vol += int(v_str)
                        count += 1
                    except:
                        pass
        
        final_vol = int(avg_vol / count) if count > 0 else 0
        name = s.get('name')
        
        processed_sources.append({
            'id': s.get('index'),
            'name': s.get('description') or name,
            'raw_name': name,
            'volume': final_vol,
            'mute': s.get('mute', False),
            'icon': '󰍬',
            'isDefault': name == defaults['source']
        })

    # Process Sink Inputs (Apps)
    processed_streams = []
    for s in sink_inputs:
        props = s.get('properties', {})
        app_name = props.get('application.name', 'Unknown App')
        
        # Determine icon based on app name
        icon = '󰎈' # Default music note
        lower_name = app_name.lower()
        if 'firefox' in lower_name or 'chrome' in lower_name: icon = '󰈹'
        elif 'spotify' in lower_name: icon = ''
        elif 'discord' in lower_name: icon = '󰙯'
        elif 'steam' in lower_name: icon = '󰓓'
        elif 'term' in lower_name: icon = '󰆍'
        
        vol_obj = s.get('volume', {})
        avg_vol = 0
        count = 0
        if isinstance(vol_obj, dict):
            for channel, data in vol_obj.items():
                if isinstance(data, dict) and 'value_percent' in data:
                    v_str = data['value_percent'].strip('%')
                    try:
                        avg_vol += int(v_str)
                        count += 1
                    except:
                        pass
        
        final_vol = int(avg_vol / count) if count > 0 else 0

        processed_streams.append({
            'id': s.get('index'),
            'name': app_name,
            'volume': final_vol,
            'mute': s.get('mute', False),
            'icon': icon,
            'sink': s.get('sink') # The sink ID this app is using
        })

    return {
        'sinks': processed_sinks,
        'sources': processed_sources,
        'streams': processed_streams
    }

if __name__ == "__main__":
    # If run with 'loop', it prints updates indefinitely
    # For now, just print once
    print(json.dumps(get_audio_state()))
    # Simple polling loop if arg provided
    if len(sys.argv) > 1 and sys.argv[1] == 'loop':
        while True:
            time.sleep(2)
            print(json.dumps(get_audio_state()))
            sys.stdout.flush()
