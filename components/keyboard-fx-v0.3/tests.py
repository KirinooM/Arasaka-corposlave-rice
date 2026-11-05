#!/usr/bin/env python3
"""Non-interactive tests for KeyFX event filtering. No sound playback or input capture."""
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parent / "receiver.py"
spec = importlib.util.spec_from_file_location("arasaka_keyfx_receiver", src)
receiver = importlib.util.module_from_spec(spec)
spec.loader.exec_module(receiver)

cases = {
    b"custom>>arasaka-keyfx,letter": "letter",
    b"custom>>arasaka-keyfx,space": "space",
    b"custom>>arasaka-keyfx,enter": "enter",
    b"custom>>arasaka-keyfx,backspace": "backspace",
    b"custom>>arasaka-keyfx,typedPassword": None,
    b"custom>>arasaka-keyfx,letter;anything": None,
    b"custom>>other,letter": None,
}
for raw, expected in cases.items():
    assert receiver.category_from_event(raw) == expected, raw
print(f"Category parser: {len(cases)} checks passed")
