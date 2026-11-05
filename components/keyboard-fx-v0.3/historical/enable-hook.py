#!/usr/bin/env python3
"""Safe v0.2->v0.3 migration; touches only the marked keyboard hook block."""
from pathlib import Path
from datetime import datetime
import shutil, getpass, re
if getpass.getuser() != 'corposlave':
    raise SystemExit('Only run as corposlave')
config = Path.home()/'.config/hypr/hyprland.lua'
if not config.exists() or 'hl.bind(' not in config.read_text():
    raise SystemExit('Unrecognized Hyprland config: no changes made')
s = config.read_text()
new = '-- ARASAKA KEYFX V0.3 BEGIN\n' + (Path(__file__).parent/'keyfx/keyboard-hook.lua').read_text() + '-- ARASAKA KEYFX V0.3 END'
# Require exactly a single known marked block, or no block. Prevent duplicate subscriptions.
if '-- ARASAKA KEYFX V0.3 BEGIN' in s:
    print('v0.3 hook already installed; not changing anything')
    raise SystemExit(0)
start='-- ARASAKA KEYFX V0.2 BEGIN'
end='-- ARASAKA KEYFX V0.2 END'
if start in s or end in s:
    pattern = re.compile(r'-- ARASAKA KEYFX V0\.2 BEGIN.*?-- ARASAKA KEYFX V0\.2 END', re.S)
    if len(pattern.findall(s)) != 1:
        raise SystemExit('Unrecognized v0.2 hook markers; no changes made')
    updated = pattern.sub(lambda _: new, s)
else:
    if 'hl.on("input.keyboard.key"' in s:
        raise SystemExit('An unmarked keyboard hook exists; no changes made')
    updated = s.rstrip() + '\n\n' + new + '\n'
backup = config.with_name(f'hyprland.lua.before-keyfx-v03-{datetime.now():%Y%m%d-%H%M%S}')
shutil.copy2(config, backup)
config.write_text(updated)
print('Updated Hyprland key event hook. Backup:',backup)
