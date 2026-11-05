#!/usr/bin/env python3
"""Arasaka key-event category sound player. Listens to Hyprland socket2 categories only; never logs or stores keys.

Requires libpulse-simple, available with standard PipeWire-Pulse/PulseAudio installs.
All audio samples are user-supplied Opera GX Cyberpunk 2077 samples, converted to 48 kHz mono PCM.
"""
import array
import glob
import ctypes as C
import os
from pathlib import Path
import random
import select
import signal
import socket
import sys
import threading
import time
import wave

RATE = 48000
FRAME = 480       # 10 ms; small buffers for prompt sound feedback
MAX_VOICES = 12
VOLUME = 0.24     # intentionally low to protect hearing from very frequent clicks
SOCKET = Path(os.environ.get('XDG_RUNTIME_DIR', f'/run/user/{os.getuid()}')) / 'arasaka-keyfx.sock'
SAMPLES = Path(__file__).resolve().parent / 'sounds'

class SampleSpec(C.Structure):
    _fields_ = [('format', C.c_int), ('rate', C.c_uint32), ('channels', C.c_uint8)]

class Audio:
    def __init__(self):
        self.lib = C.CDLL('libpulse-simple.so.0')
        self.lib.pa_simple_new.argtypes = [C.c_char_p, C.c_char_p, C.c_int, C.c_char_p, C.c_char_p,
                                            C.POINTER(SampleSpec), C.c_void_p, C.c_void_p, C.POINTER(C.c_int)]
        self.lib.pa_simple_new.restype = C.c_void_p
        self.lib.pa_simple_write.argtypes = [C.c_void_p, C.c_void_p, C.c_size_t, C.POINTER(C.c_int)]
        self.lib.pa_simple_write.restype = C.c_int
        self.lib.pa_simple_free.argtypes = [C.c_void_p]
        self.spec = SampleSpec(3, RATE, 1)  # PA_SAMPLE_S16LE
        err = C.c_int(0)
        self.stream = self.lib.pa_simple_new(None, b'Arasaka Keyboard FX', 1, None,
                                             b'Keypress Sound', C.byref(self.spec), None, None, C.byref(err))
        if not self.stream:
            raise RuntimeError(f'Could not open PulseAudio/PipeWire output (error {err.value})')

    def play_block(self, block):
        raw = block.tobytes()
        buf = C.create_string_buffer(raw)
        err = C.c_int(0)
        if self.lib.pa_simple_write(self.stream, buf, len(raw), C.byref(err)) < 0:
            raise RuntimeError(f'Audio write failed ({err.value})')

    def close(self):
        if self.stream:
            self.lib.pa_simple_free(self.stream)
            self.stream = None

def load(path):
    with wave.open(str(path), 'rb') as w:
        if (w.getframerate(), w.getnchannels(), w.getsampwidth()) != (RATE, 1, 2):
            raise ValueError(f'Unexpected PCM format: {path.name}')
        data = array.array('h')
        data.frombytes(w.readframes(w.getnframes()))
        if sys.byteorder != 'little':
            data.byteswap()
        return [int(value * VOLUME) for value in data]

class Mixer:
    def __init__(self, sources):
        self.sources = sources
        self.voices = []
        self.lock = threading.Lock()
        self.running = True
        self.audio = Audio()

    def add(self, category):
        files = self.sources.get(category)
        if files:
            with self.lock:
                if len(self.voices) >= MAX_VOICES:
                    self.voices.pop(0)
                self.voices.append([random.choice(files), 0])

    def run(self):
        try:
            while self.running:
                with self.lock:
                    active = self.voices
                    self.voices = []
                    block = array.array('h', [0]) * FRAME
                    for samples, pos in active:
                        count = min(FRAME, len(samples) - pos)
                        for i in range(count):
                            value = block[i] + samples[pos + i]
                            block[i] = max(-32768, min(32767, value))
                        pos += count
                        if pos < len(samples):
                            self.voices.append([samples, pos])
                self.audio.play_block(block)
        finally:
            self.audio.close()


def category_from_event(line):
    """Accept only these exact four categories. Never process or retain actual keycodes."""
    prefix = b'custom>>arasaka-keyfx,'
    if not line.startswith(prefix):
        return None
    suffix = line[len(prefix):]
    if suffix in (b'letter', b'enter', b'space', b'backspace'):
        return suffix.decode('ascii')
    return None


def hypr_socket_candidates():
    """Find the active Hyprland event socket without needing input-device access."""
    runtime = Path(os.environ.get('XDG_RUNTIME_DIR', f'/run/user/{os.getuid()}'))
    his = os.environ.get('HYPRLAND_INSTANCE_SIGNATURE', '')
    first = runtime / 'hypr' / his / '.socket2.sock' if his else None
    candidates = []
    if first and first.exists():
        candidates.append(first)
    remaining = [Path(p) for p in glob.glob(str(runtime / 'hypr' / '*' / '.socket2.sock'))]
    remaining.sort(key=lambda p: p.stat().st_mtime if p.exists() else 0, reverse=True)
    return candidates + [p for p in remaining if p not in candidates]


def read_hypr_events(mixer, stop):
    """One persistent stream reader. No keypress subprocesses, logs, or files."""
    while not stop.is_set():
        active = False
        for address in hypr_socket_candidates():
            if stop.is_set():
                return
            try:
                with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
                    s.settimeout(1.0)
                    s.connect(str(address))
                    active = True
                    pending = b''
                    while not stop.is_set():
                        try:
                            chunk = s.recv(4096)
                        except socket.timeout:
                            continue
                        if not chunk:
                            break
                        pending += chunk
                        if len(pending) > 32768:
                            pending = b''
                        while b'\n' in pending:
                            line, pending = pending.split(b'\n', 1)
                            category = category_from_event(line.strip())
                            if category:
                                mixer.add(category)
            except (OSError, ValueError):
                continue
            if active:
                break
        stop.wait(0.5 if active else 1.0)

def main():
    sources = {
        'letter': [load(x) for x in sorted(SAMPLES.glob('letter_*.wav'))],
        'space': [load(SAMPLES / 'space.wav')],
        'enter': [load(SAMPLES / 'enter.wav')],
        'backspace': [load(SAMPLES / 'backspace.wav')]
    }
    assert len(sources['letter']) == 19, '19 letter samples required'
    mixer = Mixer(sources)
    sock = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
    if SOCKET.exists():
        SOCKET.unlink()   # only this user can write within own XDG_RUNTIME_DIR
    sock.bind(str(SOCKET))
    os.chmod(SOCKET, 0o600)
    sock.settimeout(0.2)

    def shutdown(*_):
        mixer.running = False
        raise KeyboardInterrupt

    signal.signal(signal.SIGTERM, shutdown)
    thread = threading.Thread(target=mixer.run, daemon=True)
    thread.start()
    stop_events = threading.Event()
    event_thread = threading.Thread(target=read_hypr_events, args=(mixer, stop_events), daemon=True)
    event_thread.start()
    try:
        while mixer.running:
            try:
                category = sock.recv(32).decode('ascii', 'ignore')
            except socket.timeout:
                continue
            if category in sources:
                mixer.add(category)
    except KeyboardInterrupt:
        pass
    finally:
        mixer.running = False
        stop_events.set()
        sock.close()
        try:
            SOCKET.unlink()
        except FileNotFoundError:
            pass
        thread.join(timeout=1)
        event_thread.join(timeout=1)

if __name__ == '__main__':
    main()
