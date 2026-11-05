import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Networking
import Quickshell.Bluetooth

ShellRoot {
    id: root
    property bool awakeEnabled: false

    IpcHandler {
        target: "arasaka"
        function toggle(): void {
            root.openDashboard()
        }
    }

    // Arasaka Corposlave dashboard v0.6 | Quickshell 0.3.x / Hyprland
    property color bg: "#161014"
    property color raised: "#27161d"
    property color accent: "#cf2845"
    property color fg: "#f4dce1"
    property color muted: "#a38c92"
    // Dashboard v0.6: utilities, media, session. No dock.
    property int brightnessPercent: 60
    property bool draggingBrightness: false
    property bool powerProfilesAvailable: false
    property string powerProfileName: "unavailable"
    property bool cavaAvailable: false
    property var cavaBands: []
    property string confirmationAction: ""
    property var btAdapter: Bluetooth.defaultAdapter
    property var btDevices: btAdapter ? btAdapter.devices.values : []
    property bool barShown: true
    property bool dashOpen: false
    property bool glitching: false
    property bool specialActive: false
    property int glitchFrame: 0
    property int scrambleStep: 0
    property string scrambleText: "ARASAKA CORPORATION"
    // Native NetworkManager integration avoids parsing network names or exposing passwords
    // as command-line arguments. Quickshell 0.3.1+ Networking API.
    property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) || null
    property var wifiNetworks: wifiDevice ? wifiDevice.networks.values : []
    property var activeWifi: wifiNetworks.find(n => n.connected) || null
    property bool wifiConnected: !!activeWifi
    property int wifiStrength: activeWifi ? Math.round(activeWifi.signalStrength * 100) : 0
    property string wifiSsid: activeWifi ? activeWifi.name : "Disconnected"
    property var pendingNetwork: null
    property bool wifiPasswordPrompt: false
    property string wifiMessage: ""
    // Native PipeWire sink list, while existing wpctl controls the volume slider.
    property var audioSinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream && n.type === "Audio/Sink")
    property string audioMessage: ""
    property int volumePercent: 0
    property bool audioMuted: false
    property bool draggingVolume: false
    property string dateTimeLabel: "--/--/---- --:--"
    property int batteryPercent: -1
    property string batteryState: "Unknown"
    property bool batteryPresent: false
    // Quickshell talks to browsers and players through the standard Linux MPRIS bus.
    // Prefer an actively playing source, otherwise show the first available source.
    property var mediaPlayer: {
        const players = Mpris.players.values;
        return players.find(p => p.isPlaying) || (players.length ? players[0] : null);
    }
    property var occupiedWorkspaceIds: [1]
    property int workspaceNumber: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id > 0
                                   ? Hyprland.focusedWorkspace.id : 1
    // Minimum of 3 numbered bubbles; up to 4 if that many are occupied.
    // When the special workspace is open, display only S.
    property var visibleWorkspaceNumbers: specialActive ? ["S"] : computeVisibleWorkspaces()

    function computeVisibleWorkspaces() {
        const active = Math.max(1, Math.min(10, workspaceNumber));
        let occupied = occupiedWorkspaceIds.filter(n => n >= 1 && n <= 10);
        occupied.push(active);
        occupied = [...new Set(occupied)];
        const target = occupied.length >= 4 ? 4 : 3;
        occupied.sort((a,b) => Math.abs(a-active)-Math.abs(b-active) || a-b);
        let shown = occupied.slice(0, target);
        // Fill empty slots with nearby numbered workspaces rather than showing only 1-2.
        for (let radius = 1; shown.length < target && radius < 10; ++radius) {
            for (const candidate of [active+radius, active-radius]) {
                if (candidate >= 1 && candidate <= 10 && !shown.includes(candidate)) {
                    shown.push(candidate);
                    if (shown.length === target) break;
                }
            }
        }
        return shown.sort((a,b)=>a-b);
    }
    function wifiUsesPsk(net) {
        if (!net) return false;
        return net.security === WifiSecurityType.WpaPsk
            || net.security === WifiSecurityType.Wpa2Psk
            || net.security === WifiSecurityType.Sae;
    }
    function chooseWifi(net) {
        if (!net || net.stateChanging) return;
        wifiMessage = "";
        if (net.connected) {
            net.disconnect();
            wifiPasswordPrompt = false;
            pendingNetwork = null;
            wifiMessage = "Disconnecting…";
            return;
        }
        pendingNetwork = net;
        if (!net.known && wifiUsesPsk(net)) {
            wifiPasswordPrompt = true;
            wifiPasswordInput.text = "";
            wifiMessage = "Enter Wi-Fi password";
            return;
        }
        if (!net.known && net.security !== WifiSecurityType.Open && !wifiUsesPsk(net)) {
            wifiPasswordPrompt = false;
            wifiMessage = "Enterprise/other security: set up in NetworkManager first.";
            return;
        }
        wifiPasswordPrompt = false;
        net.connect();
        wifiMessage = "Connecting to " + net.name + "…";
    }
    function submitWifiPassword() {
        if (!pendingNetwork || !wifiUsesPsk(pendingNetwork)) return;
        const password = wifiPasswordInput.text;
        if (password.length === 0) return;
        // Native D-Bus API; no command-line password, logs, or temporary password file.
        pendingNetwork.connectWithPsk(password);
        wifiPasswordInput.text = "";
        wifiPasswordPrompt = false;
        wifiMessage = "Connecting to " + pendingNetwork.name + "…";
    }
    function selectOutput(sink) {
        if (!sink) return;
        Pipewire.preferredDefaultAudioSink = sink;
        audioMessage = "Selecting " + (sink.description || sink.nickname || sink.name) + "…";
    }
    function closePopups() {
        mediaPopup.visible = false;
        volumePopup.visible = false;
        wifiPopup.visible = false;
    }
    function adjustVolume(pct) {
        volumePercent = Math.max(0, Math.min(100, Math.round(pct)));
    }
    function commitVolume() {
        // values are clamped integer numbers, not unsanitized shell input.
        const level = (volumePercent / 100).toFixed(2);
        launch("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ " + level);
        audioMuted = false;
    }
    function revealBar() {
        barShown = true;
        hideTimer.restart();
    }
    function openDashboard() {
        closePopups();
        if (dashOpen) { dashOpen = false; revealBar(); return; }
        dashOpen = false;
        confirmationAction = "";
        glitching = true;
        scrambleStep = 0;
        scrambleText = scramble("ARASAKA CORPORATION", 0);
        glitchFrame = 0;
        glitchTicker.start();
        glitchDone.restart();
        glitchSound.startDetached();
        revealBar();
    }
    function scramble(target, progress) {
        const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789#%$@&/\\|";
        let result = "";
        const resolved = Math.floor(target.length * progress / 15);
        for (let i = 0; i < target.length; ++i) {
            if (target[i] === " ") result += " ";
            else if (i < resolved) result += target[i];
            else result += alphabet[Math.floor(Math.random() * alphabet.length)];
        }
        return result;
    }
    function setBrightness(percent) {
        brightnessPercent = Math.max(5, Math.min(100, Math.round(percent)));
    }
    function commitBrightness() {
        const pct = Math.round(brightnessPercent);
        launch("brightnessctl -c backlight set " + pct + "%");
    }
    function setPowerProfile(profile) {
        if (!powerProfilesAvailable) return;
        if (["power-saver", "balanced", "performance"].indexOf(profile) < 0) return;
        launch("powerprofilesctl set " + profile);
        powerProfileName = profile;
    }
    function showNetworksFromDashboard() {
        dashOpen = false;
        barShown = true;
        closePopups();
        wifiPopup.visible = true;
        revealBar();
    }
    function confirmSession(action) {
        confirmationAction = action;
    }
    function executeSession() {
        const action = confirmationAction;
        confirmationAction = "";
        dashOpen = false;
        if (action === "logout") launch("hyprctl dispatch exit");
        else if (action === "sleep") launch("systemctl suspend");
        else if (action === "reboot") launch("systemctl reboot");
        else if (action === "shutdown") launch("systemctl poweroff");
    }
    function launch(cmd) {
        launcher.command = ["sh", "-c", cmd];
        launcher.startDetached();
    }

    Timer {
        id: hideTimer
        interval: 1800
        repeat: false
        running: true
        onTriggered: if (!dashOpen && !glitching && !topHover.hovered && !mediaPopup.visible && !volumePopup.visible && !wifiPopup.visible) root.barShown = false
    }
    Timer {
        id: glitchDone
        interval: 480
        repeat: false
        onTriggered: {
            root.glitching = false;
            glitchTicker.stop();
            root.dashOpen = true;
            textTicker.restart();
        }
    }
    Timer {
        id: glitchTicker
        interval: 40
        repeat: true
        onTriggered: root.glitchFrame = Math.min(11, root.glitchFrame + 1)
    }
    Timer {
        id: textTicker
        interval: 38
        repeat: true
        onTriggered: {
            root.scrambleStep++;
            root.scrambleText = root.scramble("ARASAKA CORPORATION", root.scrambleStep);
            if (root.scrambleStep >= 15) {
                root.scrambleText = "ARASAKA CORPORATION";
                stop();
            }
        }
    }
    Process {
        id: glitchSound
        command: ["sh", "-c", "pw-play \"$HOME/.config/quickshell/corposlave/glitch.wav\" 2>/dev/null || aplay -q \"$HOME/.config/quickshell/corposlave/glitch.wav\" 2>/dev/null"]
    }
    Process { id: launcher }
    // cava provides live audio spectrum values; only run when the dashboard is open.
    // If cava is missing, show an honest idle line rather than a fake sound animation.
    Process {
        id: cavaProcess
        command: ["sh", "-c", "exec cava -p ~/.config/quickshell/corposlave/cava.conf"]
        running: root.dashOpen && root.cavaAvailable
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => {
                const numbers = data.trim().split(" ").map(Number).filter(x => isFinite(x));
                if (numbers.length > 4) root.cavaBands = numbers.map(x => Math.max(0, Math.min(1, x/1000)));
            }
        }
    }

    // Prefix-tagged status output keeps missing services from shifting fields.
    // A separate read-only script provides Wi-Fi signal, PipeWire volume and sysfs battery.
    Process {
        id: statusProbe
        command: ["sh", "-c", "sh \"$HOME/.config/quickshell/corposlave/status.sh\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                for (const line of lines) {
                    const parts = line.split("|");
                    if (parts[0] === "DATE") root.dateTimeLabel = parts.slice(1).join("|");
                    if (parts[0] === "AWAKE") root.awakeEnabled = parts[1] === "1";
                    if (parts[0] === "VOLUME") {
                        // Avoid overwriting the thumb while the slider is dragged.
                        if (!root.draggingVolume) root.volumePercent = Math.max(0, Math.min(100, Number(parts[1]) || 0));
                        root.audioMuted = parts[2] === "1";
                    }
                    if (parts[0] === "BATTERY") {
                        root.batteryPercent = Number(parts[1]);
                        root.batteryPresent = parts[1] !== "-1";
                        root.batteryState = parts.slice(2).join("|");
                    }
                    if (parts[0] === "BRIGHTNESS" && !root.draggingBrightness)
                        root.brightnessPercent = Math.max(1, Math.min(100, Number(parts[1]) || 60));
                    if (parts[0] === "PROFILE") {
                        root.powerProfilesAvailable = parts[1] === "1";
                        root.powerProfileName = parts[2] || "unavailable";
                    }
                    if (parts[0] === "CAVA") root.cavaAvailable = parts[1] === "1";
                }
            }
        }
    }
    Process {
        id: workspaceProbe
        command: ["sh", "-c", "hyprctl -j monitors; printf '\n--WORKSPACES--\n'; hyprctl -j workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const sections = text.split("--WORKSPACES--");
                    if (sections.length < 2) return;
                    const monitors = JSON.parse(sections[0]);
                    const workspaces = JSON.parse(sections[1]);
                    const mon = monitors.find(m => m.focused) || monitors[0];
                    const special = mon && mon.specialWorkspace;
                    root.specialActive = !!(special && special.name && special.name.startsWith("special:"));
                    const normal = mon && mon.activeWorkspace;
                    if (normal && normal.id > 0) root.workspaceNumber = normal.id;
                    root.occupiedWorkspaceIds = workspaces
                        .filter(w => w.id >= 1 && w.id <= 10)
                        .map(w => w.id);
                } catch (error) {
                    console.warn("Corposlave workspace probe:", error);
                }
            }
        }
    }
    // Only listen to the network currently being connected; never print a PSK.
    Connections {
        target: root.pendingNetwork
        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets && root.wifiUsesPsk(root.pendingNetwork)) {
                root.wifiPasswordPrompt = true;
                wifiPasswordInput.text = "";
                root.wifiMessage = "Password needed or incorrect. Try again.";
            } else {
                root.wifiMessage = "Connection failed: " + ConnectionFailReason.toString(reason);
            }
        }
        function onConnectedChanged() {
            if (root.pendingNetwork && root.pendingNetwork.connected) {
                root.wifiMessage = "Connected to " + root.pendingNetwork.name;
                root.wifiPasswordPrompt = false;
                wifiPasswordInput.text = "";
            }
        }
    }
    Timer {
        id: wifiRescanTimer
        interval: 220; repeat: false
        onTriggered: if (root.wifiDevice && wifiPopup.visible && Networking.wifiEnabled)
                         root.wifiDevice.scannerEnabled = true
    }
    function updateStates() {
        if (!statusProbe.running) statusProbe.running = true;
        if (!workspaceProbe.running) workspaceProbe.running = true;
    }
    Timer { interval: 3000; running: true; repeat: true; onTriggered: root.updateStates() }
    Component.onCompleted: updateStates()
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name.indexOf("workspace") >= 0 || event.name.indexOf("activespecial") >= 0 || event.name.indexOf("focusedmon") >= 0 || event.name.indexOf("createworkspace") >= 0 || event.name.indexOf("destroyworkspace") >= 0) {
                root.revealBar();
                if (!workspaceProbe.running) workspaceProbe.running = true;
            }
        }
    }

    // ARASAKA KEYFX V0.2: service state only; no keyboard input access from Quickshell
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

    // Top shell: three independent-looking islands inside ONE auto-hiding panel.
    PanelWindow {
        id: topBar
        anchors { top: true; left: true; right: true }
        implicitHeight: root.barShown ? 44 : 3
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        Item {
            anchors.fill: parent
            Rectangle { anchors.fill: parent; color: root.barShown ? "transparent" : "#1da72335" }
            HoverHandler {
                id: topHover
                onHoveredChanged: {
                    if (hovered) { root.barShown = true; hideTimer.stop(); }
                    else hideTimer.restart();
                }
            }
            // Left island: plain ARASAKA text, up to 4 workspace bubbles,
            // then month/day/year and 24-hour clock. Special workspace shows S alone.
            Rectangle {
                visible: root.barShown
                x: 10; y: 5; width: leftContents.implicitWidth + 20; height: 34
                radius: 11; color: root.bg; border.width: 1; border.color: "#65303d"
                Row {
                    id: leftContents
                    anchors.centerIn: parent; spacing: 6
                    Text {
                        text: "ARASAKA"; color: root.fg
                        font.family: "monospace"; font.bold: true; font.pixelSize: 11
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle { width: 1; height: 16; color: "#63303b"; anchors.verticalCenter: parent.verticalCenter }
                    Repeater {
                        model: root.visibleWorkspaceNumbers
                        delegate: Rectangle {
                            required property var modelData
                            property bool isSpecial: modelData === "S"
                            property bool isCurrent: isSpecial ? root.specialActive : modelData === root.workspaceNumber
                            width: isCurrent ? 20 : 19
                            height: width
                            radius: width / 2
                            color: isCurrent ? root.accent : "#39242b"
                            border.width: isCurrent ? 1 : 0
                            border.color: "#ffa1b3"
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                anchors.centerIn: parent
                                text: String(parent.modelData)
                                font.family: "monospace"; font.pixelSize: 9
                                font.bold: parent.isCurrent
                                color: parent.isCurrent ? "white" : root.muted
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (isSpecial) Hyprland.dispatch("togglespecialworkspace");
                                    else Hyprland.dispatch("workspace " + modelData);
                                    root.revealBar();
                                }
                            }
                        }
                    }
                    Rectangle { width: 1; height: 16; color: "#63303b"; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: root.dateTimeLabel
                        color: root.fg
                        font.family: "monospace"; font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
            // Center island: Arasaka emblem extracted from the approved reference artwork.
            Rectangle {
                id: centerIsland
                visible: root.barShown
                anchors.horizontalCenter: parent.horizontalCenter
                y: 5; width: 46; height: 34; radius: 11
                color: "#401522"; border.width: 1; border.color: "#ae435a"
                Image {
                    anchors.centerIn: parent
                    width: 28; height: 28
                    source: Qt.resolvedUrl("arasaka-logo.png")
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: root.openDashboard()
                }
            }
            // Right island: Wi-Fi strength icon, volume popup, media, battery fill + percentage.
            Rectangle {
                id: rightIsland
                visible: root.barShown
                x: parent.width - width - 10; y: 5
                width: rightItems.implicitWidth + 18; height: 34
                radius: 11; color: root.bg; border.width: 1; border.color: "#65303d"
                Row {
                    id: rightItems
                    anchors.centerIn: parent; spacing: 10

                    Item {
                        width: 25; height: 25
                        anchors.verticalCenter: parent.verticalCenter
                        Canvas {
                            id: wifiCanvas
                            anchors.fill: parent
                            onPaint: {
                                const c = getContext("2d");
                                c.clearRect(0, 0, width, height);
                                const s = root.wifiConnected ? root.wifiStrength : 0;
                                c.lineWidth = 2;
                                c.lineCap = "round";
                                for (let i = 0; i < 3; ++i) {
                                    c.beginPath();
                                    c.strokeStyle = (s >= (i+1)*26) ? "#f0dbe1" : "#5c3d45";
                                    c.arc(width/2, 23, 5 + i*4, Math.PI*1.25, Math.PI*1.75);
                                    c.stroke();
                                }
                                c.fillStyle = root.wifiConnected ? "#f0dbe1" : "#d3374f";
                                c.beginPath(); c.arc(width/2, 22.5, 1.7, 0, Math.PI*2); c.fill();
                                if (!root.wifiConnected) {
                                    c.strokeStyle = "#d3374f";
                                    c.lineWidth = 2;
                                    c.beginPath(); c.moveTo(18, 4); c.lineTo(23, 9); c.moveTo(23, 4); c.lineTo(18, 9); c.stroke();
                                }
                            }
                            Connections {
                                target: root
                                function onWifiStrengthChanged() { wifiCanvas.requestPaint(); }
                                function onWifiConnectedChanged() { wifiCanvas.requestPaint(); }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const next = !wifiPopup.visible;
                                root.closePopups(); wifiPopup.visible = next;
                                root.revealBar();
                            }
                        }
                    }
                    Item {
                        width: 24; height: 25
                        anchors.verticalCenter: parent.verticalCenter
                        Canvas {
                            id: soundCanvas
                            anchors.fill: parent
                            onPaint: {
                                const c = getContext("2d"); c.clearRect(0, 0, width, height);
                                c.fillStyle = "#f0dbe1";
                                c.beginPath(); c.moveTo(2, 10); c.lineTo(7, 10);
                                c.lineTo(13, 5); c.lineTo(13, 20); c.lineTo(7, 15); c.lineTo(2, 15); c.closePath(); c.fill();
                                c.strokeStyle = root.audioMuted ? "#e0485b" : "#f0dbe1";
                                c.lineWidth = 1.8; c.lineCap = "round";
                                if (root.audioMuted) {
                                    c.beginPath(); c.moveTo(16, 9); c.lineTo(23, 16);
                                    c.moveTo(23, 9); c.lineTo(16, 16); c.stroke();
                                } else {
                                    c.beginPath(); c.arc(12, 12.5, 6.5, -0.9, 0.9); c.stroke();
                                    if (root.volumePercent > 45) {
                                        c.beginPath(); c.arc(12, 12.5, 10.5, -0.75, 0.75); c.stroke();
                                    }
                                }
                            }
                            Connections {
                                target: root
                                function onVolumePercentChanged() { soundCanvas.requestPaint(); }
                                function onAudioMutedChanged() { soundCanvas.requestPaint(); }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const next = !volumePopup.visible;
                                root.closePopups(); volumePopup.visible = next;
                                root.revealBar();
                            }
                        }
                    }
                    Rectangle { width: 1; height: 15; color: "#63303b"; anchors.verticalCenter: parent.verticalCenter }
                    Rectangle {
                        width: 55; height: 25; radius: 7
                        anchors.verticalCenter: parent.verticalCenter
                        color: mediaButton.containsMouse || mediaPopup.visible ? "#67253b" : "#321d26"
                        border.width: 1
                        border.color: mediaPopup.visible ? root.accent : "#714052"
                        Text {
                            anchors.centerIn: parent
                            text: "♫ MEDIA"
                            color: root.fg; font.pixelSize: 9; font.family: "monospace"; font.bold: true
                        }
                        MouseArea {
                            id: mediaButton
                            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const next = !mediaPopup.visible;
                                root.closePopups(); mediaPopup.visible = next;
                                root.revealBar();
                            }
                        }
                    }
                    // Keyboard audio click toggler, entirely separate from volume mute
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
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Item {
                            width: 27; height: 17
                            Rectangle {
                                x: 0; y: 1; width: 23; height: 15; radius: 3
                                color: "transparent"; border.width: 1.5; border.color: root.fg
                                Rectangle {
                                    x: 2; y: 2; height: parent.height - 4; radius: 1
                                    width: root.batteryPresent ? Math.max(1, (parent.width-4) * root.batteryPercent / 100) : 0
                                    color: root.batteryPercent <= 20 ? "#e4435a" : "#e8d7dd"
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: root.batteryState === "Charging"
                                    text: "⚡"; color: root.bg; font.pixelSize: 10
                                }
                            }
                            Rectangle { x: 23; y: 5; width: 3; height: 7; radius: 1; color: root.fg }
                        }
                        Text {
                            text: root.batteryPresent ? root.batteryPercent + "%" : "--%"
                            color: root.batteryPercent <= 20 ? "#ff6d81" : root.fg
                            font.family: "monospace"; font.pixelSize: 10; font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }

        // NetworkManager picker: list visible APs, toggle Wi-Fi, refresh, connect,
        // disconnect and securely request PSKs for new personal networks.
        PopupWindow {
            id: wifiPopup
            visible: false; grabFocus: true
            anchor.window: topBar
            anchor.rect.x: Math.max(8, topBar.width - width - 10)
            anchor.rect.y: topBar.height
            width: 344; height: 422; color: "transparent"
            onVisibleChanged: {
                if (root.wifiDevice) root.wifiDevice.scannerEnabled = visible && Networking.wifiEnabled;
                if (visible) { root.barShown = true; hideTimer.stop(); }
                else {
                    root.wifiPasswordPrompt = false;
                    root.pendingNetwork = null;
                    wifiPasswordInput.text = "";
                    hideTimer.restart();
                }
            }
            Rectangle {
                anchors.fill: parent; radius: 12
                color: "#f2180d14"; border.width: 1; border.color: "#b13b55"
                Column {
                    anchors.fill: parent; anchors.margins: 13; spacing: 9
                    Row {
                        width: parent.width; height: 28; spacing: 8
                        Text {
                            text: "NETWORK"; color: root.accent
                            font.bold: true; font.pixelSize: 12; font.family: "monospace"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Item { width: Math.max(0, parent.width - 212); height: 1 }
                        Rectangle {
                            width: 85; height: 27; radius: 7
                            color: Networking.wifiEnabled ? "#633044" : "#32212a"
                            border.width: 1; border.color: Networking.wifiEnabled ? root.accent : "#64434f"
                            Text {
                                anchors.centerIn: parent
                                text: Networking.wifiEnabled ? "Wi-Fi ON" : "Wi-Fi OFF"
                                color: root.fg; font.pixelSize: 10; font.family: "monospace"
                            }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Networking.wifiEnabled = !Networking.wifiEnabled;
                                    if (root.wifiDevice) root.wifiDevice.scannerEnabled = Networking.wifiEnabled;
                                    root.wifiPasswordPrompt = false;
                                    wifiPasswordInput.text = "";
                                }
                            }
                        }
                    }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: !Networking.wifiHardwareEnabled ? "Wi-Fi hardware switch disabled"
                              : root.wifiConnected ? "CONNECTED  ·  " + root.wifiSsid + "  ·  " + root.wifiStrength + "%"
                              : "NOT CONNECTED"
                        color: root.fg; font.pixelSize: 11; font.family: "monospace"
                    }
                    Row {
                        width: parent.width; height: 28
                        Text {
                            text: "AVAILABLE NETWORKS"; color: root.muted; font.pixelSize: 10
                            font.family: "monospace"; anchors.verticalCenter: parent.verticalCenter
                        }
                        Item { width: Math.max(0, parent.width - 227); height: 1 }
                        Rectangle {
                            width: 80; height: 25; radius: 6
                            color: "#3a1d28"; border.width: 1; border.color: "#7a3649"
                            Text { anchors.centerIn: parent; text: "↻ SCAN"; color: root.fg; font.pixelSize: 10 }
                            MouseArea {
                                anchors.fill: parent
                                enabled: Networking.wifiEnabled && !!root.wifiDevice
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    root.wifiDevice.scannerEnabled = false;
                                    wifiRescanTimer.restart();
                                    root.wifiMessage = "Refreshing networks…";
                                }
                            }
                        }
                    }
                    Rectangle {
                        width: parent.width
                        height: root.wifiPasswordPrompt ? 157 : 268
                        radius: 8; color: "#1d141a"; clip: true
                        ListView {
                            id: networkList
                            anchors.fill: parent; anchors.margins: 4
                            clip: true
                            spacing: 3
                            model: Networking.wifiEnabled ? root.wifiNetworks : []
                            delegate: Rectangle {
                                required property var modelData
                                property var net: modelData
                                width: ListView.view.width; height: 37; radius: 6
                                color: net.connected ? "#522332" : (networkRowMouse.containsMouse ? "#39202a" : "transparent")
                                Row {
                                    anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                    spacing: 7
                                    Text {
                                        text: Math.round(net.signalStrength * 100) + "%"
                                        width: 37; color: net.connected ? "#ff869b" : root.muted
                                        font.pixelSize: 10; anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: net.name || "Hidden network"
                                        width: 156; elide: Text.ElideRight
                                        color: root.fg; font.pixelSize: 11
                                        font.bold: net.connected; anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: net.connected ? "✓" : net.stateChanging ? "…" : net.security === WifiSecurityType.Open ? "" : "⌁"
                                        color: root.accent; font.pixelSize: 13
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: net.connected ? "DISCONNECT" : "CONNECT"
                                        color: root.muted; font.family: "monospace"; font.pixelSize: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                MouseArea {
                                    id: networkRowMouse
                                    anchors.fill: parent; hoverEnabled: true
                                    enabled: !net.stateChanging
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: root.chooseWifi(net)
                                }
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: !Networking.wifiEnabled || networkList.count === 0
                                text: !Networking.wifiEnabled ? "Wi-Fi is disabled"
                                      : !root.wifiDevice ? "NetworkManager Wi-Fi not available"
                                      : "Searching for networks…"
                                color: root.muted; font.pixelSize: 11
                            }
                        }
                    }
                    Column {
                        width: parent.width; spacing: 6
                        visible: root.wifiPasswordPrompt
                        height: root.wifiPasswordPrompt ? 103 : 0
                        Text {
                            text: "PASSWORD  ·  " + (root.pendingNetwork ? root.pendingNetwork.name : "")
                            color: root.fg; font.family: "monospace"; font.pixelSize: 10
                            elide: Text.ElideRight; width: parent.width
                        }
                        Rectangle {
                            width: parent.width; height: 28; radius: 6
                            color: "#38252f"; border.color: "#a13d53"; border.width: 1
                            TextInput {
                                id: wifiPasswordInput
                                anchors.fill: parent; anchors.margins: 6
                                echoMode: TextInput.Password
                                color: root.fg; selectionColor: root.accent
                                font.pixelSize: 12; clip: true
                                Keys.onReturnPressed: root.submitWifiPassword()
                            }
                            Text {
                                visible: wifiPasswordInput.text.length === 0
                                text: "Wi-Fi password"; color: root.muted
                                font.pixelSize: 10; anchors.left: parent.left; anchors.leftMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Row {
                            spacing: 9
                            Rectangle {
                                width: 92; height: 27; radius: 6; color: "#703044"
                                Text { anchors.centerIn: parent; text: "CONNECT"; font.pixelSize: 10; color: root.fg }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: root.submitWifiPassword()
                                }
                            }
                            Rectangle {
                                width: 75; height: 27; radius: 6; color: "#352029"
                                Text { anchors.centerIn: parent; text: "CANCEL"; font.pixelSize: 10; color: root.fg }
                                MouseArea {
                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                    onClicked: { root.wifiPasswordPrompt = false; root.pendingNetwork = null; wifiPasswordInput.text = ""; }
                                }
                            }
                        }
                    }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: root.wifiMessage || (root.wifiConnected ? "Click connected network to disconnect" : "Select an available network")
                        color: root.muted; font.pixelSize: 10; font.family: "monospace"
                    }
                }
            }
        }

        // Speaker menu: slider/mute plus native PipeWire output device picker.
        PopupWindow {
            id: volumePopup
            visible: false; grabFocus: true
            anchor.window: topBar
            anchor.rect.x: Math.max(8, topBar.width - width - 10)
            anchor.rect.y: topBar.height
            width: 320; height: 327; color: "transparent"
            onVisibleChanged: {
                if (visible) { root.barShown = true; hideTimer.stop(); }
                else hideTimer.restart();
            }
            Rectangle {
                anchors.fill: parent; color: "#f2180d14"
                border.width: 1; border.color: "#b13b55"; radius: 12
                Column {
                    anchors.fill: parent; anchors.margins: 15; spacing: 12
                    Row {
                        width: parent.width
                        Text { text: "OUTPUT VOLUME"; color: root.accent; font.bold: true; font.pixelSize: 11; font.family: "monospace" }
                        Item { width: parent.width - 184; height: 1 }
                        Text { text: root.volumePercent + "%"; color: root.fg; font.pixelSize: 11 }
                    }
                    Rectangle {
                        id: volumeTrack
                        width: parent.width; height: 9; radius: 5; color: "#54343f"
                        Rectangle {
                            width: volumeTrack.width * root.volumePercent / 100
                            height: parent.height; radius: 5; color: root.accent
                        }
                        Rectangle {
                            x: Math.max(0, Math.min(parent.width - width, parent.width * root.volumePercent / 100 - width/2))
                            y: -5; width: 14; height: 19; radius: 7
                            color: root.fg; border.color: root.accent; border.width: 2
                        }
                        MouseArea {
                            anchors.fill: parent; anchors.margins: -7
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse => {
                                root.draggingVolume = true;
                                root.adjustVolume(100 * (mouse.x + 7) / volumeTrack.width);
                            }
                            onPositionChanged: mouse => {
                                if (pressed) root.adjustVolume(100 * (mouse.x + 7) / volumeTrack.width);
                            }
                            onReleased: { root.draggingVolume = false; root.commitVolume(); }
                            onCanceled: root.draggingVolume = false
                        }
                    }
                    Row {
                        spacing: 12
                        Rectangle {
                            width: 78; height: 28; radius: 7
                            color: root.audioMuted ? "#743045" : "#30202a"
                            border.width: 1; border.color: "#843a4e"
                            Text { anchors.centerIn: parent; text: root.audioMuted ? "UNMUTE" : "MUTE"; color: root.fg; font.pixelSize: 10; font.family: "monospace" }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.launch("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle");
                                    root.audioMuted = !root.audioMuted;
                                }
                            }
                        }
                        Text { text: "Drag to adjust"; color: root.muted; font.pixelSize: 10; anchors.verticalCenter: parent.verticalCenter }
                    }
                    Rectangle { width: parent.width; height: 1; color: "#64303e" }
                    Text {
                        text: "OUTPUT DEVICE"; color: root.accent
                        font.bold: true; font.pixelSize: 11; font.family: "monospace"
                    }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: Pipewire.defaultAudioSink ? (Pipewire.defaultAudioSink.description || Pipewire.defaultAudioSink.nickname || Pipewire.defaultAudioSink.name) : "No active output"
                        color: root.muted; font.pixelSize: 10
                    }
                    Rectangle {
                        width: parent.width; height: 124; radius: 7
                        color: "#1c1419"; clip: true
                        ListView {
                            id: sinkList
                            anchors.fill: parent; anchors.margins: 4
                            spacing: 3; clip: true
                            model: root.audioSinks
                            delegate: Rectangle {
                                required property var modelData
                                property var sink: modelData
                                property bool active: Pipewire.defaultAudioSink === sink
                                width: ListView.view.width; height: 34; radius: 6
                                color: active ? "#512332" : (sinkMouse.containsMouse ? "#38212b" : "transparent")
                                Row {
                                    anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                                    spacing: 9
                                    Text {
                                        text: active ? "●" : "○"
                                        color: active ? "#ff7894" : root.muted
                                        font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Text {
                                        text: sink.description || sink.nickname || sink.name
                                        width: 244; elide: Text.ElideRight
                                        color: root.fg; font.pixelSize: 11
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                MouseArea {
                                    id: sinkMouse
                                    anchors.fill: parent; hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.selectOutput(sink)
                                }
                            }
                            Text {
                                anchors.centerIn: parent; visible: sinkList.count === 0
                                text: "No PipeWire outputs found"
                                color: root.muted; font.pixelSize: 11
                            }
                        }
                    }
                    Text {
                        width: parent.width; elide: Text.ElideRight
                        text: root.audioMessage || "Select speakers, HDMI, Bluetooth, USB…"
                        color: root.muted; font.pixelSize: 10
                    }
                }
            }
        }

        // Anchor the media controls directly below the right-hand island.
        // A popup is preferable to stretching the bar when a player starts.
        PopupWindow {
            id: mediaPopup
            visible: false
            grabFocus: true
            anchor.window: topBar
            anchor.rect.x: Math.max(8, topBar.width - width - 12)
            anchor.rect.y: topBar.height
            width: 326
            height: 188
            color: "transparent"
            onVisibleChanged: {
                if (visible) { root.barShown = true; hideTimer.stop(); }
                else hideTimer.restart();
            }

            Rectangle {
                anchors.fill: parent
                radius: 14
                color: "#f2180d14"
                border.width: 1; border.color: "#b13b55"

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 9
                    Row {
                        width: parent.width
                        spacing: 8
                        Text {
                            text: "MEDIA CONTROL"
                            color: root.accent
                            font.family: "monospace"; font.bold: true; font.pixelSize: 12
                        }
                        Text {
                            text: root.mediaPlayer ? (root.mediaPlayer.identity || "PLAYER") : "OFFLINE"
                            color: root.muted
                            width: 148
                            elide: Text.ElideRight
                            horizontalAlignment: Text.AlignRight
                            font.family: "monospace"; font.pixelSize: 10
                        }
                    }
                    Rectangle { width: parent.width; height: 1; color: "#6a2a3c" }
                    Row {
                        width: parent.width; height: 79; spacing: 11
                        Rectangle {
                            width: 79; height: 79; radius: 8
                            color: "#2e1b25"; clip: true
                            Image {
                                id: coverArt
                                anchors.fill: parent
                                source: root.mediaPlayer && root.mediaPlayer.trackArtUrl ? root.mediaPlayer.trackArtUrl : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true; smooth: true
                                visible: status === Image.Ready
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: coverArt.status !== Image.Ready
                                text: "♫"; color: root.accent; font.pixelSize: 34
                            }
                        }
                        Column {
                            width: parent.width - 90; spacing: 5
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                width: parent.width
                                text: root.mediaPlayer ? (root.mediaPlayer.trackTitle || "Untitled media") : "No active media"
                                elide: Text.ElideRight
                                color: root.fg; font.bold: true; font.pixelSize: 13
                            }
                            Text {
                                width: parent.width
                                text: root.mediaPlayer ? (root.mediaPlayer.trackArtist || "Browser / media player") : "Start a video or song in Zen"
                                elide: Text.ElideRight
                                color: root.muted; font.pixelSize: 11
                            }
                            Text {
                                width: parent.width
                                text: root.mediaPlayer ? (root.mediaPlayer.trackAlbum || "") : ""
                                elide: Text.ElideRight
                                color: root.muted; font.pixelSize: 10
                            }
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 15
                        Repeater {
                            model: [
                                {label: "⏮", kind: "previous"},
                                {label: "▶ / ⏸", kind: "toggle"},
                                {label: "⏭", kind: "next"}
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                property bool available: {
                                    const p = root.mediaPlayer;
                                    if (!p) return false;
                                    if (modelData.kind === "previous") return p.canGoPrevious;
                                    if (modelData.kind === "next") return p.canGoNext;
                                    return p.canTogglePlaying;
                                }
                                width: modelData.kind === "toggle" ? 78 : 62
                                height: 34
                                radius: 9
                                color: available ? "#47202e" : "#211820"
                                border.width: 1
                                border.color: available ? root.accent : "#433039"
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.kind === "toggle" && root.mediaPlayer
                                        ? (root.mediaPlayer.isPlaying ? "⏸" : "▶")
                                        : modelData.label
                                    color: parent.available ? root.fg : "#77646a"
                                    font.pixelSize: 17
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    enabled: parent.available
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: {
                                        const p = root.mediaPlayer;
                                        if (!p) return;
                                        if (modelData.kind === "previous") p.previous();
                                        else if (modelData.kind === "next") p.next();
                                        else p.togglePlaying();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Fullscreen signal-corruption overlay and accessible three-section dashboard.
    // Window overlay cannot actually alter pixels of another application on Wayland;
    // the layered graphic reproduces the perception of RGB ghosting and tearing.
    PanelWindow {
        id: dashboard
        visible: root.glitching || root.dashOpen
        anchors { top: true; left: true; right: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        focusable: true
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: root.glitching ? "#1b080d14" : "#d9000004"
            MouseArea {
                anchors.fill: parent
                onClicked: { root.dashOpen = false; root.confirmationAction = ""; root.revealBar(); }
            }
        }
        Image {
            anchors.fill: parent
            visible: root.glitching
            source: Qt.resolvedUrl("glitch_frames/frame_" + (root.glitchFrame < 10 ? "0" : "") + root.glitchFrame + ".png")
            fillMode: Image.Stretch
            smooth: false
            cache: true
        }
        Rectangle {
            anchors.fill: parent
            visible: root.glitching && (root.glitchFrame === 3 || root.glitchFrame === 8)
            color: root.glitchFrame === 3 ? "#45e5233d" : "#26c7f4ff"
        }
        Rectangle {
            id: dashFrame
            visible: root.dashOpen
            anchors.centerIn: parent
            width: Math.min(parent.width - 36, 1050)
            height: Math.min(parent.height - 40, 720)
            radius: 15
            color: "#f4130d13"
            border.width: 1
            border.color: "#a63b4e"
            clip: true

            // top stripe with faint technical engraving
            Rectangle { width: parent.width; height: 3; color: root.accent }
            Column {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 9
                Row {
                    width: parent.width; height: 48
                    spacing: 14
                    Image {
                        source: Qt.resolvedUrl("arasaka-logo.png")
                        width: 42; height: 42; fillMode: Image.PreserveAspectFit
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Column {
                        width: parent.width - 105
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text { text: root.scrambleText; color: root.fg; font.family: "monospace"; font.pixelSize: 20; font.bold: true }
                        Text { text: "EMPLOYEE CONTROL TERMINAL    //    AUTHORIZED WORKSTATION"; color: root.muted; font.family: "monospace"; font.pixelSize: 10 }
                    }
                    Rectangle {
                        width: 35; height: 35; radius: 8
                        color: exitMouse.containsMouse ? "#8d253d" : "#3a1d28"
                        border.width: 1; border.color: "#824050"
                        anchors.verticalCenter: parent.verticalCenter
                        Text { anchors.centerIn: parent; text: "×"; color: root.fg; font.pixelSize: 22 }
                        MouseArea {
                            id: exitMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: { root.dashOpen = false; root.confirmationAction = ""; root.revealBar(); }
                        }
                    }
                }
                Rectangle { width: parent.width; height: 1; color: "#69323f" }

                Flickable {
                    id: dashScroll
                    width: parent.width
                    height: parent.height - 77
                    clip: true
                    contentWidth: width
                    contentHeight: dashContents.implicitHeight
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    Column {
                        id: dashContents
                        width: dashScroll.width
                        spacing: 10

                        // SECTION 01: utilities, no unnecessary CPU/GPU monitors.
                        Rectangle {
                            width: parent.width; height: 260; radius: 10
                            color: "#251820"; border.width: 1; border.color: "#66303c"
                            Column {
                                anchors.fill: parent; anchors.margins: 12; spacing: 10
                                Row {
                                    width: parent.width; height: 19
                                    Text { text: "01  /  UTILITIES"; font.family: "monospace"; font.pixelSize: 12; font.bold: true; color: "#f3657b" }
                                    Item { width: parent.width - 235; height: 1 }
                                    Text { text: "DEVICE CONTROL"; font.family: "monospace"; font.pixelSize: 10; color: root.muted }
                                }
                                Row {
                                    width: parent.width; height: 198; spacing: 10
                                    // NETWORK
                                    Rectangle {
                                        width: (parent.width - 20)/3; height: parent.height; radius: 9
                                        color: "#171217"; border.width: 1; border.color: "#58303c"
                                        Column {
                                            anchors.fill: parent; anchors.margins: 12; spacing: 9
                                            Text { text: "NETWORK"; color: root.fg; font.bold: true; font.pixelSize: 11; font.family: "monospace" }
                                            Text {
                                                width: parent.width; elide: Text.ElideRight
                                                text: root.wifiConnected ? root.wifiSsid + "   /   " + root.wifiStrength + "%" : "Not connected"
                                                color: root.muted; font.pixelSize: 10
                                            }
                                            Row {
                                                spacing: 7
                                                Rectangle {
                                                    width: 91; height: 30; radius: 7
                                                    color: Networking.wifiEnabled ? "#603040" : "#31232a"
                                                    border.width: 1; border.color: "#944052"
                                                    Text { anchors.centerIn: parent; text: Networking.wifiEnabled ? "Wi-Fi ON" : "Wi-Fi OFF"; color: root.fg; font.pixelSize: 10 }
                                                    MouseArea {
                                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                                                    }
                                                }
                                                Rectangle {
                                                    width: 112; height: 30; radius: 7; color: "#34222b"
                                                    border.width: 1; border.color: "#7b3a4b"
                                                    Text { anchors.centerIn: parent; text: "NETWORKS ›"; color: root.fg; font.pixelSize: 10 }
                                                    MouseArea {
                                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                        onClicked: root.showNetworksFromDashboard()
                                                    }
                                                }
                                            }
                                            Text { text: "Scan / connect / disconnect"; color: root.muted; font.pixelSize: 10 }
                                        }
                                    }
                                    // BLUETOOTH
                                    Rectangle {
                                        width: (parent.width - 20)/3; height: parent.height; radius: 9
                                        color: "#171217"; border.width: 1; border.color: "#58303c"
                                        Column {
                                            anchors.fill: parent; anchors.margins: 12; spacing: 8
                                            Text { text: "BLUETOOTH"; color: root.fg; font.bold: true; font.pixelSize: 11; font.family: "monospace" }
                                            Row {
                                                spacing: 8; height: 26
                                                Rectangle {
                                                    width: 97; height: 27; radius: 7
                                                    color: root.btAdapter && root.btAdapter.enabled ? "#603040" : "#31232a"
                                                    border.width: 1; border.color: "#944052"
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: !root.btAdapter ? "NO ADAPTER" : root.btAdapter.enabled ? "BT ON" : "BT OFF"
                                                        font.pixelSize: 10; color: root.fg
                                                    }
                                                    MouseArea {
                                                        anchors.fill: parent; enabled: !!root.btAdapter; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                        onClicked: if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled
                                                    }
                                                }
                                                Text {
                                                    text: root.btDevices.length + " devices"; color: root.muted; font.pixelSize: 10
                                                    anchors.verticalCenter: parent.verticalCenter
                                                }
                                            }
                                            Repeater {
                                                model: root.btDevices.slice(0, 2)
                                                delegate: Rectangle {
                                                    required property var modelData
                                                    property var device: modelData
                                                    width: parent.width; height: 27; radius: 6
                                                    color: "#34222b"
                                                    Text {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        anchors.left: parent.left; anchors.leftMargin: 8
                                                        width: parent.width-65; elide: Text.ElideRight
                                                        text: device.name || device.deviceName
                                                        font.pixelSize: 10; color: root.fg
                                                    }
                                                    Text {
                                                        anchors.right: parent.right; anchors.rightMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: device.connected ? "ON" : "LINK"
                                                        color: device.connected ? "#ff7187" : root.muted
                                                        font.pixelSize: 10
                                                    }
                                                    MouseArea {
                                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                        onClicked: device.connected ? device.disconnect() : device.connect()
                                                    }
                                                }
                                            }
                                            Text {
                                                visible: root.btDevices.length === 0
                                                text: root.btAdapter ? "No nearby/known devices shown" : "Bluetooth unavailable"
                                                color: root.muted; font.pixelSize: 10
                                            }
                                        }
                                    }
                                    // BRIGHTNESS AND POWER PROFILE
                                    Rectangle {
                                        width: (parent.width - 20)/3; height: parent.height; radius: 9
                                        color: "#171217"; border.width: 1; border.color: "#58303c"
                                        Column {
                                            anchors.fill: parent; anchors.margins: 12; spacing: 10
                                            Row {
                                                spacing: 8
                                                Text { text: "BRIGHTNESS"; color: root.fg; font.bold: true; font.pixelSize: 11; font.family: "monospace" }
                                                Text { text: root.brightnessPercent + "%"; color: root.muted; font.pixelSize: 10 }
                                            }
                                            Rectangle {
                                                id: brightTrack
                                                width: parent.width; height: 9; radius: 4; color: "#55313d"
                                                Rectangle { width: parent.width * root.brightnessPercent/100; height: parent.height; color: root.accent; radius: 4 }
                                                Rectangle {
                                                    x: Math.max(0, Math.min(parent.width-12, parent.width*root.brightnessPercent/100-6))
                                                    width: 12; height: 17; y: -4; radius: 5; color: root.fg
                                                }
                                                MouseArea {
                                                    anchors.fill: parent; anchors.margins: -6
                                                    cursorShape: Qt.PointingHandCursor
                                                    onPressed: mouse => {
                                                        root.draggingBrightness = true;
                                                        root.setBrightness(100*(mouse.x+6)/brightTrack.width);
                                                    }
                                                    onPositionChanged: mouse => {
                                                        if (pressed) root.setBrightness(100*(mouse.x+6)/brightTrack.width);
                                                    }
                                                    onReleased: { root.draggingBrightness = false; root.commitBrightness(); }
                                                    onCanceled: root.draggingBrightness = false
                                                }
                                            }
                                            Text { text: "POWER PROFILE"; color: root.fg; font.bold: true; font.pixelSize: 11; font.family: "monospace" }
                                            Row {
                                                spacing: 7
                                                Repeater {
                                                    model: [{name:"SAVE",profile:"power-saver"},{name:"BAL",profile:"balanced"},{name:"PERF",profile:"performance"}]
                                                    delegate: Rectangle {
                                                        required property var modelData
                                                        width: 58; height: 27; radius: 6
                                                        color: root.powerProfileName === modelData.profile ? "#6b263b" : "#30202a"
                                                        border.width: 1; border.color: root.powerProfileName === modelData.profile ? root.accent : "#5b3641"
                                                        Text { anchors.centerIn: parent; text: modelData.name; color: root.powerProfilesAvailable ? root.fg : "#776b6c"; font.pixelSize: 10 }
                                                        MouseArea {
                                                            anchors.fill: parent; enabled: root.powerProfilesAvailable
                                                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                            onClicked: root.setPowerProfile(modelData.profile)
                                                        }
                                                    }
                                                }
                                            }
                                            Text {
                                                visible: !root.powerProfilesAvailable
                                                text: "Power profile service unavailable"
                                                color: "#b998a1"; font.pixelSize: 9
                                            }
                                            // ARASAKA AWAKE: repair-bench mode. Manual locking always works.
                                            Rectangle {
                                                width: parent.width; height: 32; radius: 7
                                                color: root.awakeEnabled ? "#6c2940" : "#30202a"
                                                border.width: 1
                                                border.color: root.awakeEnabled ? root.accent : "#68404a"
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: root.awakeEnabled ? "AWAKE ON  ·  DISABLE" : "AWAKE OFF  ·  ENABLE"
                                                    color: root.fg; font.pixelSize: 10
                                                    font.bold: true; font.family: "monospace"
                                                }
                                                MouseArea {
                                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                                        root.awakeEnabled = !root.awakeEnabled;
                                                        root.launch("$HOME/.local/bin/arasaka-awake " + (root.awakeEnabled ? "on" : "off"));
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // SECTION 02: actual player data + real audio-reactive trace from cava.
                        Rectangle {
                            width: parent.width; height: 250; radius: 10
                            color: "#251820"; border.width: 1; border.color: "#66303c"
                            Column {
                                anchors.fill: parent; anchors.margins: 12; spacing: 9
                                Row {
                                    width: parent.width; height: 19
                                    Text { text: "02  /  MEDIA"; color: "#f3657b"; font.pixelSize: 12; font.bold: true; font.family: "monospace" }
                                    Item { width: parent.width - 243; height: 1 }
                                    Text { text: "AUDIO & PLAYBACK"; color: root.muted; font.pixelSize: 10; font.family: "monospace" }
                                }
                                Row {
                                    width: parent.width; height: 165; spacing: 14
                                    Rectangle {
                                        width: 112; height: 112; radius: 8; color: "#34232e"; clip: true
                                        Image {
                                            id: dashboardCover
                                            anchors.fill: parent
                                            source: root.mediaPlayer && root.mediaPlayer.trackArtUrl ? root.mediaPlayer.trackArtUrl : ""
                                            fillMode: Image.PreserveAspectCrop; asynchronous: true
                                            visible: status === Image.Ready
                                        }
                                        Text { anchors.centerIn: parent; visible: dashboardCover.status !== Image.Ready; text: "♫"; color: root.accent; font.pixelSize: 37 }
                                    }
                                    Column {
                                        width: 245; spacing: 10
                                        Text {
                                            width: parent.width; elide: Text.ElideRight
                                            text: root.mediaPlayer ? (root.mediaPlayer.trackTitle || "Untitled media") : "No media playing"
                                            color: root.fg; font.bold: true; font.pixelSize: 15
                                        }
                                        Text {
                                            width: parent.width; elide: Text.ElideRight
                                            text: root.mediaPlayer ? (root.mediaPlayer.trackArtist || root.mediaPlayer.identity || "Browser") : "Play something in Zen"
                                            color: root.muted; font.pixelSize: 11
                                        }
                                        Row {
                                            spacing: 9
                                            Repeater {
                                                model: [{ label:"⏮", kind:"previous" }, { label:"▶ / ⏸", kind:"toggle" }, { label:"⏭", kind:"next" }]
                                                delegate: Rectangle {
                                                    required property var modelData
                                                    property bool playable: {
                                                        const p=root.mediaPlayer;
                                                        if (!p) return false;
                                                        return modelData.kind === "previous" ? p.canGoPrevious : modelData.kind === "next" ? p.canGoNext : p.canTogglePlaying;
                                                    }
                                                    width: modelData.kind === "toggle" ? 79 : 58; height: 34; radius: 7
                                                    color: playable ? "#592334" : "#2a2028"
                                                    border.width: 1; border.color: playable ? root.accent : "#54333e"
                                                    Text {
                                                        anchors.centerIn: parent; font.pixelSize: 15
                                                        color: playable ? root.fg : "#786a71"
                                                        text: modelData.kind === "toggle" && root.mediaPlayer ? (root.mediaPlayer.isPlaying ? "⏸" : "▶") : modelData.label
                                                    }
                                                    MouseArea {
                                                        anchors.fill: parent; enabled: parent.playable
                                                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                                        onClicked: {
                                                            const p=root.mediaPlayer;
                                                            if (!p) return;
                                                            if (modelData.kind === "previous") p.previous();
                                                            else if (modelData.kind === "next") p.next();
                                                            else p.togglePlaying();
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                        Text {
                                            text: root.mediaPlayer ? root.mediaPlayer.identity || "MPRIS PLAYER" : "NO PLAYER"
                                            color: root.muted; font.pixelSize: 10
                                        }
                                    }
                                    Rectangle { width: 1; height: parent.height; color: "#60303b" }
                                    Column {
                                        width: parent.width - 112 - 245 - 28 - 1
                                        spacing: 9
                                        Row {
                                            width: parent.width; spacing: 10
                                            Text { text: "WAVE TRACE"; color: root.fg; font.bold: true; font.pixelSize: 10; font.family: "monospace" }
                                            Text {
                                                text: root.cavaAvailable ? "LIVE" : "CAVA NOT INSTALLED"
                                                color: root.cavaAvailable ? "#f75e76" : root.muted; font.pixelSize: 10
                                            }
                                        }
                                        Rectangle {
                                            width: parent.width; height: 54; color: "#110e12"; radius: 7
                                            border.width: 1; border.color: "#60303b"
                                            Canvas {
                                                id: dashSpectrum
                                                anchors.fill: parent
                                                anchors.margins: 3
                                                onPaint: {
                                                    const ctx = getContext("2d");
                                                    ctx.clearRect(0,0,width,height);
                                                    const series=root.cavaBands;
                                                    const n=series.length;
                                                    const mid=height/2;
                                                    ctx.strokeStyle="#51303a";
                                                    ctx.lineWidth=1;
                                                    ctx.beginPath(); ctx.moveTo(0,mid); ctx.lineTo(width,mid); ctx.stroke();
                                                    if (n<4) return;
                                                    ctx.beginPath(); ctx.moveTo(0,mid);
                                                    for (let i=0;i<n;i++) {
                                                        const v=Math.max(0, Math.min(1, series[i]));
                                                        const x=i*width/(n-1);
                                                        const y=mid-(v*height*0.40);
                                                        ctx.lineTo(x,y);
                                                    }
                                                    ctx.lineWidth=2.0; ctx.strokeStyle="#ef4f69"; ctx.stroke();
                                                    // Mirror below baseline for an oscilloscope-like trace, never bars.
                                                    ctx.beginPath(); ctx.moveTo(0,mid);
                                                    for (let i=0;i<n;i++) {
                                                        const v=Math.max(0,Math.min(1,series[i]));
                                                        ctx.lineTo(i*width/(n-1), mid+v*height*0.40);
                                                    }
                                                    ctx.lineWidth=1.2;ctx.strokeStyle="#8b3048";ctx.stroke();
                                                }
                                                Connections {
                                                    target: root
                                                    function onCavaBandsChanged() { dashSpectrum.requestPaint(); }
                                                }
                                                onWidthChanged: requestPaint()
                                                onHeightChanged: requestPaint()
                                            }
                                        }
                                        Row {
                                            spacing: 9
                                            Text { text: "VOL"; color: root.muted; font.pixelSize: 10 }
                                            Rectangle {
                                                id: dashVolumeTrack
                                                width: Math.max(65, dashSpectrum.width - 92); height: 8; radius: 4; color: "#50313b"
                                                Rectangle { width: parent.width*root.volumePercent/100; height: parent.height; radius: 4; color: root.accent }
                                                MouseArea {
                                                    anchors.fill: parent; anchors.margins: -5
                                                    cursorShape: Qt.PointingHandCursor
                                                    onPressed: mouse => { root.draggingVolume=true; root.adjustVolume(100*(mouse.x+5)/dashVolumeTrack.width); }
                                                    onPositionChanged: mouse => { if (pressed) root.adjustVolume(100*(mouse.x+5)/dashVolumeTrack.width); }
                                                    onReleased: { root.draggingVolume=false; root.commitVolume(); }
                                                    onCanceled: root.draggingVolume=false
                                                }
                                            }
                                            Text { text: root.volumePercent + "%"; color: root.fg; font.pixelSize: 10 }
                                        }
                                        Row {
                                            spacing: 8
                                            Rectangle {
                                                width: 59; height: 25; radius: 6; color: root.audioMuted ? "#703046" : "#38232d"
                                                Text { anchors.centerIn: parent; text: root.audioMuted ? "UNMUTE" : "MUTE"; color: root.fg; font.pixelSize: 9 }
                                                MouseArea {
                                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                    onClicked: { root.launch("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"); root.audioMuted = !root.audioMuted; }
                                                }
                                            }
                                            Rectangle {
                                                width: 134; height: 25; radius: 6; color: "#38232d"
                                                Text { anchors.centerIn: parent; text: "AUDIO OUTPUTS ›"; color: root.fg; font.pixelSize: 9 }
                                                MouseArea {
                                                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                    onClicked: {
                                                        root.dashOpen = false;
                                                        root.closePopups();
                                                        volumePopup.visible = true;
                                                        root.revealBar();
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // SECTION 03: explicit safety confirmation before log out/suspend/reboot/poweroff.
                        Rectangle {
                            width: parent.width; height: root.confirmationAction ? 139 : 104; radius: 10
                            color: "#251820"; border.width: 1; border.color: "#66303c"
                            Column {
                                anchors.fill: parent; anchors.margins: 12; spacing: 10
                                Text { text: "03  /  SESSION CONTROL"; color: "#f3657b"; font.pixelSize: 12; font.bold: true; font.family: "monospace" }
                                Row {
                                    width: parent.width; spacing: 10
                                    Repeater {
                                        model: [
                                            { name: "LOCK", action: "lock" },
                                            { name: "SLEEP", action: "sleep" },
                                            { name: "LOG OUT", action: "logout" },
                                            { name: "RESTART", action: "reboot" },
                                            { name: "SHUTDOWN", action: "shutdown" }
                                        ]
                                        delegate: Rectangle {
                                            required property var modelData
                                            width: (parent.width-40)/5; height: 37; radius: 8
                                            color: modelData.action === "shutdown" ? "#692236" : "#35202b"
                                            border.width: 1; border.color: "#814052"
                                            Text { anchors.centerIn: parent; text: modelData.name; color: root.fg; font.pixelSize: 11; font.bold: true; font.family: "monospace" }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (modelData.action === "lock") { root.dashOpen=false; root.launch("hyprlock"); }
                                                    else root.confirmSession(modelData.action);
                                                }
                                            }
                                        }
                                    }
                                }
                                Row {
                                    visible: !!root.confirmationAction
                                    spacing: 10
                                    Text {
                                        text: "CONFIRM " + root.confirmationAction.toUpperCase() + "? Unsaved work could be lost."
                                        color: "#ff9daf"; font.pixelSize: 11
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Rectangle {
                                        width: 92; height: 26; radius: 5; color: "#8c2b40"
                                        Text { anchors.centerIn: parent; text: "CONFIRM"; color: "white"; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.executeSession() }
                                    }
                                    Rectangle {
                                        width: 75; height: 26; radius: 5; color: "#33232b"
                                        Text { anchors.centerIn: parent; text: "CANCEL"; color: root.fg; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.confirmationAction = "" }
                                    }
                                }
                            }
                        }
                        Text { text: "ARASAKA SYSTEMS  //  YOUR COMPLIANCE IS APPRECIATED."; color: "#977d86"; font.family: "monospace"; font.pixelSize: 10 }
                    }
                }
            }
        }
    }
}
