#!/usr/bin/env python3
# Auto-name sway workspaces based on visible windows
import json, subprocess

def get_tree():
    return json.loads(subprocess.check_output(['swaymsg', '-t', 'get_tree']).decode())

def get_workspaces():
    return json.loads(subprocess.check_output(['swaymsg', '-t', 'get_workspaces']).decode())

workspaces = get_workspaces()
for ws in workspaces:
    name = ws['name']
    num = ws['num']
    tree = get_tree()
    nodes = []
    def find_output(o):
        if o.get('type') == 'output':
            for c in o.get('nodes', []):
                find_ws(c, num)
    def find_ws(c, target):
        if c.get('type') == 'workspace' and c.get('num') == target:
            nodes.extend(c.get('nodes', []))
            nodes.extend(c.get('floating_nodes', []))
        for child in c.get('nodes', []):
            find_ws(child, target)
    for o in tree.get('nodes', []):
        find_output(o)
    labels = []
    for n in nodes:
        app_id = n.get('app_id') or ''
        wclass = n.get('window_properties', {}).get('class') or ''
        labels.append(app_id or wclass)
    new_name = ' '.join(sorted(set(labels))[:3])
    if new_name:
        new_name = f"{new_name}"
    else:
        new_name = str(num)
    if name != new_name:
        subprocess.run(['swaymsg', f'rename workspace "{name}" to "{new_name}"'], capture_output=True)
