#!/usr/bin/env python3
"""Adds one keyboard toggle to the *existing* working Quickshell top bar; backs it up."""
from pathlib import Path
from datetime import datetime
import shutil

p = Path.home() / '.config/quickshell/corposlave/shell.qml'
if not p.exists():
    raise SystemExit(f'ERROR: Missing working shell: {p}')
s = p.read_text()
marker = '// ARASAKA KEYFX V0.2'
if marker in s:
    raise SystemExit('Keyboard FX button already installed; no changes needed.')
anchor = '    // Top shell: three independent-looking islands inside ONE auto-hiding panel.'
needle = '''                    Rectangle { width: 1; height: 15; color: "#63303b"; anchors.verticalCenter: parent.verticalCenter }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Item {
                            width: 27; height: 17'''
if s.count(anchor) != 1 or s.count(needle) != 1 or '    Process { id: launcher }' not in s:
    raise SystemExit('Working bar differs from expected template. NO CHANGES MADE; send shell.qml snippet for a targeted patch.')

props = '''    // ARASAKA KEYFX V0.2: service state only; no keyboard input access from Quickshell
    property bool keyFxActive: false
    Process {
        id: keyFxProbe
        command: ["sh", "-c", "systemctl --user is-active arasaka-keyfx.service 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: root.keyFxActive = text.trim() === "active"
        }
    }
    Timer {
        interval: 1200; running: true; repeat: true
        onTriggered: if (!keyFxProbe.running) keyFxProbe.running = true
    }
'''
button = '''                    // Keyboard audio click toggler, entirely separate from volume mute
                    Rectangle {
                        id: keyFxButton
                        width: 32; height: 25; radius: 6
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.keyFxActive ? "#6c2137" : "#291920"
                        border.width: 1
                        border.color: root.keyFxActive ? root.accent : "#50303c"
                        Canvas {
                            id: keyFxGlyph
                            anchors.centerIn: parent
                            width: 21; height: 17
                            onPaint: {
                                const c = getContext("2d"); c.clearRect(0, 0, width, height);
                                c.strokeStyle = root.keyFxActive ? "#ff5b76" : "#9b8490";
                                c.lineWidth = 1.4;
                                c.strokeRect(1.5, 3, 18, 12);
                                for (let row=0; row<2; ++row)
                                    for (let col=0; col<4; ++col) c.strokeRect(3+col*4, 5+row*3, 2, 1.4);
                                c.beginPath(); c.moveTo(6, 12); c.lineTo(15, 12); c.stroke();
                                if (!root.keyFxActive) {
                                    c.strokeStyle = "#d34256"; c.lineWidth = 1.7;
                                    c.beginPath(); c.moveTo(1, 16); c.lineTo(20, 1); c.stroke();
                                }
                            }
                            Connections {
                                target: root
                                function onKeyFxActiveChanged() { keyFxGlyph.requestPaint(); }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.launch("/home/corposlave/.local/bin/arasaka-keyfx toggle");
                                root.revealBar();
                            }
                        }
                    }
                    Rectangle { width: 1; height: 15; color: "#63303b"; anchors.verticalCenter: parent.verticalCenter }
'''

patched = s.replace(anchor, props+'\n'+anchor,1).replace(needle,button+'''                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Item {
                            width: 27; height: 17''',1)

backup=p.with_name(f'shell.qml.before-keyfx-{datetime.now():%Y%m%d-%H%M%S}')
shutil.copy2(p,backup)
p.write_text(patched)
print('Added Arasaka keyboard toggle. Backup:',backup)
