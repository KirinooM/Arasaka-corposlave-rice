// Corposlave Reactor v1.3 — retained scene graph, monitor-aware layout.
import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

ShellRoot {
    FloatingWindow {
        id: reactor
        title: "Corposlave Reactor"
        // Quickshell uses logical monitor dimensions, not physical pixels.
        // Leave a margin to avoid scaling/decoration clipping.
        implicitWidth: Math.min(1450, Math.max(620, (screen ? screen.width : 1280) - 48))
        implicitHeight: Math.min(840, Math.max(480, (screen ? screen.height : 800) - 56))
        color: "transparent"
        visible: true

        property var spectrum: []
        property real energy: 0
        property var player: {
            const p = Mpris.players.values;
            return p.find(x => x.isPlaying && /spotify/i.test(x.identity || x.desktopEntry || ""))
                || p.find(x => x.isPlaying)
                || p.find(x => /spotify/i.test(x.identity || x.desktopEntry || ""))
                || p[0] || null;
        }

        Process {
            id: cava
            command: ["cava", "-p", Quickshell.shellDir + "/cava.conf"]
            running: true
            stdout: SplitParser {
                onRead: data => {
                    const values = data.trim().split(";").map(x => Number(x) / 1000);
                    if (values.length < 32) return;
                    const previous = reactor.spectrum;
                    const smooth = [];
                    let total = 0;
                    for (let i = 0; i < 64; i++) {
                        const raw = Math.max(0, Math.min(1, values[i] || 0));
                        const filtered = Math.max(raw, (previous[i] || 0) * 0.66);
                        smooth.push(filtered);
                        total += filtered;
                    }
                    reactor.spectrum = smooth;
                    reactor.energy = Math.min(1, total / 64 * 4.6);
                }
            }
            stderr: SplitParser {
                onRead: data => console.warn("CAVA:", data)
            }
        }

        onClosed: Qt.quit()

        Item {
            id: design
            width: 1450
            height: 840
            anchors.centerIn: parent
            scale: Math.min(reactor.width / width, reactor.height / height)

        Rectangle {
            id: glass
            anchors.fill: parent
            radius: 28
            color: "#D90A080C"
            border.width: 1
            border.color: "#9B7C1B30"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 7
                radius: 23
                color: "transparent"
                border.width: 1
                border.color: "#3EAB2039"
            }

            Rectangle {
                id: headerDrag
                x: 20; y: 12; width: parent.width - 40; height: 75
                color: "transparent"
                MouseArea {
                    anchors.fill: parent
                    onPressed: reactor.startSystemMove()
                }
            }

            Text {
                x: 34; y: 28
                color: "#F44B5E"
                font.family: "monospace"
                font.pixelSize: 12
                font.letterSpacing: 3
                font.bold: true
                text: "ARASAKA  //  NEURAL AUDIO"
            }
            Text {
                x: 34; y: 50
                color: "#A58D94"
                font.family: "monospace"
                font.pixelSize: 10
                font.letterSpacing: 2
                text: "CORPOSLAVE    |    REACTOR CORE 01"
            }
            Text {
                x: parent.width - 110; y: 30
                color: reactor.energy > 0.025 ? "#F25769" : "#8E6D78"
                font.family: "monospace"
                font.pixelSize: 11
                font.letterSpacing: 2
                text: reactor.energy > 0.025 ? "● LIVE" : "○ IDLE"
            }

            Rectangle {
                x: 34; y: 87; width: parent.width - 68; height: 1
                color: "#5C9D1830"
            }

            // Static circular HUD primitives + 64 audio-driven Qt Quick rectangles.
            // No large Canvas rasterization or per-frame texture uploads.
            Item {
                id: ringHud
                x: (parent.width - width) / 2
                y: 100
                width: 590
                height: 475
                readonly property real centerX: width / 2
                readonly property real centerY: height / 2

                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        readonly property real radiusValue: 146 - index * 13
                        width: radiusValue * 2 + reactor.energy * (index === 0 ? 10 : 0)
                        height: width
                        x: ringHud.centerX - width / 2
                        y: ringHud.centerY - height / 2
                        radius: width / 2
                        color: "transparent"
                        border.width: index === 0 ? 3 : 1
                        border.color: index === 0 ? "#E92C4C" : "#5D9E344A"
                    }
                }

                Repeater {
                    model: 72
                    Rectangle {
                        id: tick
                        required property int index
                        width: index % 6 === 0 ? 2 : 1
                        height: index % 6 === 0 ? 11 : 5
                        radius: width / 2
                        color: "#5BAF3553"
                        x: ringHud.centerX - width / 2
                        y: ringHud.centerY - 163 - height
                        transform: Rotation {
                            origin.x: tick.width / 2
                            origin.y: 163 + tick.height
                            angle: tick.index * 5
                        }
                    }
                }

                Repeater {
                    model: 64
                    Rectangle {
                        id: spike
                        required property int index
                        property real audio: reactor.spectrum[index] || 0
                        width: 3.4
                        height: 8 + 68 * Math.pow(audio, 0.60)
                        radius: width / 2
                        color: Qt.rgba(1, (61 + audio * 100) / 255,
                                          (82 + audio * 55) / 255, 0.48 + audio * 0.52)
                        x: ringHud.centerX - width / 2
                        y: ringHud.centerY - 168 - height
                        transform: Rotation {
                            origin.x: spike.width / 2
                            origin.y: 168 + spike.height
                            angle: spike.index * 360 / 64
                        }
                    }
                }

                Repeater {
                    model: 8
                    Rectangle {
                        id: marker
                        required property int index
                        width: 6
                        height: 18
                        radius: 3
                        color: "#FF4867"
                        x: ringHud.centerX - width / 2
                        y: ringHud.centerY - 150 - height
                        transform: Rotation {
                            origin.x: marker.width / 2
                            origin.y: 150 + marker.height
                            angle: marker.index * 45
                        }
                    }
                }
            }

            Rectangle {
                id: vinyl
                width: 228; height: 228
                radius: 114
                x: (parent.width - width) / 2
                y: 224 - (reactor.energy * 3)
                scale: 1 + reactor.energy * 0.018
                gradient: Gradient {
                    GradientStop { position: 0; color: "#1D161A" }
                    GradientStop { position: 1; color: "#070608" }
                }
                border.width: 3
                border.color: "#DB263F"

                Rectangle {
                    anchors.centerIn: parent
                    width: 198; height: 198; radius: 99
                    color: "transparent"; border.width: 1
                    border.color: "#55484A"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 182; height: 182; radius: 91
                    color: "transparent"; border.width: 1
                    border.color: "#41313B"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 166; height: 166; radius: 83
                    color: "transparent"; border.width: 1
                    border.color: "#49323A"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 136; height: 136; radius: 68
                    color: "#180D13"
                    border.color: "#C43A50"
                    border.width: 1
                }
                Image {
                    id: artwork
                    anchors.centerIn: parent
                    width: 124; height: 124
                    source: reactor.player ? reactor.player.trackArtUrl : ""
                    sourceSize.width: 248
                    sourceSize.height: 248
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Text {
                    anchors.centerIn: parent
                    visible: !artwork.visible
                    text: "A"
                    color: "#F34760"
                    font.family: "serif"
                    font.pixelSize: 70
                    font.bold: true
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 10; height: 10; radius: 5
                    color: "#FAD1D5"
                    border.width: 1; border.color: "#9D2335"
                }
            }

            Text {
                x: 60; y: 600; width: parent.width - 120
                color: "#F7E4E8"
                text: reactor.player ? (reactor.player.trackTitle || "Unknown track") : "AWAITING AUDIO FEED"
                font.pixelSize: 18
                font.bold: true
                font.family: "sans-serif"
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
            Text {
                x: 60; y: 629; width: parent.width - 120
                color: "#B88C97"
                text: reactor.player ? (reactor.player.trackArtist || reactor.player.identity || "Media source") : "PIPEWIRE  /  CAVA  /  LIVE MONITOR"
                font.pixelSize: 12
                font.family: "monospace"
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }

            Item {
                id: waveHud
                x: 52; y: 674
                width: parent.width - 104; height: 92

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: "#552B1522"
                }
                Shape {
                    anchors.fill: parent
                    ShapePath {
                        strokeWidth: 2.6
                        strokeColor: "#FF4264"
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline {
                            path: {
                                const audio = reactor.spectrum;
                                let pts = [];
                                for (let i = 0; i < 64; i++) {
                                    const v = Math.pow(Math.max(0, audio[i] || 0), 0.68);
                                    pts.push(Qt.point((i / 63) * waveHud.width,
                                                      waveHud.height / 2 - (3 + v * 41)));
                                }
                                return pts;
                            }
                        }
                    }
                    ShapePath {
                        strokeWidth: 1.8
                        strokeColor: "#A8EE315B"
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathPolyline {
                            path: {
                                const audio = reactor.spectrum;
                                let pts = [];
                                for (let i = 0; i < 64; i++) {
                                    const v = Math.pow(Math.max(0, audio[i] || 0), 0.68);
                                    pts.push(Qt.point((i / 63) * waveHud.width,
                                                      waveHud.height / 2 + (3 + v * 41)));
                                }
                                return pts;
                            }
                        }
                    }
                }
            }

            Rectangle {
                x: 34; y: 772; width: parent.width - 68; height: 1
                color: "#5C9D1830"
            }
            Text {
                x: 35; y: 787
                color: "#AE8891"
                font.family: "monospace"; font.pixelSize: 10
                font.letterSpacing: 1.3
                text: "SIGNAL " + Math.round(reactor.energy * 100) + "%   •   64 BANDS / 60 Hz INPUT"
            }
            Row {
                anchors.right: parent.right; anchors.rightMargin: 31
                y: 780; spacing: 18
                Text {
                    text: "◀◀"; color: reactor.player && reactor.player.canGoPrevious ? "#F6A2B2" : "#67525C"
                    font.pixelSize: 12
                    MouseArea { anchors.fill: parent; enabled: !!reactor.player && reactor.player.canGoPrevious; onClicked: reactor.player.previous() }
                }
                Text {
                    text: reactor.player && reactor.player.isPlaying ? "Ⅱ" : "▶"
                    color: reactor.player && reactor.player.canTogglePlaying ? "#FA526D" : "#67525C"
                    font.pixelSize: 14; font.bold: true
                    MouseArea { anchors.fill: parent; enabled: !!reactor.player && reactor.player.canTogglePlaying; onClicked: reactor.player.togglePlaying() }
                }
                Text {
                    text: "▶▶"; color: reactor.player && reactor.player.canGoNext ? "#F6A2B2" : "#67525C"
                    font.pixelSize: 12
                    MouseArea { anchors.fill: parent; enabled: !!reactor.player && reactor.player.canGoNext; onClicked: reactor.player.next() }
                }
            }
        }
        }
    }
}
