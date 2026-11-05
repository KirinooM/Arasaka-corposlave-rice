import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland

// ARASAKA Dock v0.2: independent of the Corposlave bar/dashboard.
// The hidden trigger occupies only the LAST THREE pixels of the bottom-center edge.
ShellRoot {
    id: shell

    readonly property color black: "#0b090d"
    readonly property color panel: "#21131a"
    readonly property color crimson: "#da304e"
    readonly property color cream: "#e9d7dd"
    readonly property color muted: "#a48793"

    // These are names / IDs of desktop entries, NOT guessed program paths.
    // Installed Flatpaks also publish .desktop entries.
    readonly property var favorites: [
        { name: "ZEN", glyph: "zen", keys: ["app.zen_browser.zen", "zen-browser", "Zen Browser", "zen"], fallback: "Z" },
        { name: "SPOTIFY", glyph: "spotify", keys: ["com.spotify.Client", "spotify", "Spotify"], fallback: "♫" },
        { name: "DISCORD", glyph: "discord", keys: ["vesktop", "Vesktop", "dev.vencord.Vesktop"], fallback: "D" },
        { name: "NOTES", glyph: "notes", keys: ["md.obsidian.Obsidian", "obsidian", "Obsidian", "org.kde.kate", "Kate", "KWrite"], fallback: "N" }
    ]

    function entryFor(keys) {
        for (let i = 0; i < keys.length; i++) {
            const exact = DesktopEntries.byId(keys[i]);
            if (exact) return exact;
        }
        for (let j = 0; j < keys.length; j++) {
            const fuzzy = DesktopEntries.heuristicLookup(keys[j]);
            if (fuzzy) return fuzzy;
        }
        return null;
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: dockWindow
            required property var modelData
            screen: modelData
            property bool revealed: false
            property bool launcherOpen: false
            property string notice: ""
            function openFavorite(favorite) {
                const entry = shell.entryFor(favorite.keys);
                if (entry) {
                    entry.execute();
                    notice = "";
                    launcherOpen = false;
                    revealed = false;
                } else {
                    notice = favorite.name + " isn't available in the application menu.";
                    launcherOpen = true;
                    revealed = true;
                }
            }

            Timer {
                id: hideDelay
                interval: 260
                repeat: false
                onTriggered: { if (!dockWindow.launcherOpen) dockWindow.revealed = false; }
            }
            anchors { bottom: true }
            implicitWidth: 590
            implicitHeight: 458
            color: "transparent"
            aboveWindows: true
            focusable: false
            exclusiveZone: 0
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "arasaka-corposlave-dock"

            // Wayland click-through everywhere EXCEPT the visible dock/launcher,
            // or the exact 3px trigger along the bottom-center edge.
            mask: Region { item: interactionZone }

            MouseArea {
                id: interactionZone
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: dockWindow.launcherOpen ? 558 : (dockWindow.revealed ? 470 : 290)
                height: dockWindow.launcherOpen ? 451 : (dockWindow.revealed ? 82 : 3)
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
                onEntered: {
                    hideDelay.stop();
                    dockWindow.revealed = true;
                }
                onExited: {
                    if (!dockWindow.launcherOpen) hideDelay.restart();
                }

                // The visible dock occupies only the bottom ~70px; no desktop area is reserved.
                Rectangle {
                    id: dockBody
                    visible: dockWindow.revealed
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 5
                    width: 455
                    height: 70
                    radius: 18
                    color: "#ed110d12"
                    border.width: 1
                    border.color: "#9a3448"

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        height: 1
                        color: "#8b3447"
                    }

                    Row {
                        id: pinnedRow
                        anchors.centerIn: parent
                        spacing: 9
                        Repeater {
                            model: shell.favorites
                            delegate: Rectangle {
                                id: appButton
                                required property var modelData
                                readonly property var appEntry: shell.entryFor(modelData.keys)
                                width: 67
                                height: 56
                                radius: 12
                                color: hoverArea.containsMouse ? "#44202c" : "#20151b"
                                border.width: hoverArea.containsMouse ? 1 : 0
                                border.color: "#dd4862"

                                // Deliberate fixed positioning: no Column auto-layout.
                                // The v0.1 labels slipped OUTSIDE the tile on scaled screens.
                                Image {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 4
                                    width: 28
                                    height: 28
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: Qt.resolvedUrl("icons/" + appButton.modelData.glyph + ".png")
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 5
                                    width: parent.width - 4
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: appButton.modelData.name
                                    elide: Text.ElideRight
                                    color: hoverArea.containsMouse ? "#ffffff" : shell.cream
                                    font.family: "monospace"
                                    font.pixelSize: 9
                                    font.bold: true
                                    font.letterSpacing: 0.6
                                }
                                MouseArea {
                                    id: hoverArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: dockWindow.openFavorite(appButton.modelData)
                                }
                            }
                        }

                        Rectangle {
                            width: 1
                            height: 39
                            color: "#784150"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Rectangle {
                            id: allAppsButton
                            width: 67
                            height: 56
                            radius: 12
                            color: dockWindow.launcherOpen ? "#8a233e" : (appsHover.containsMouse ? "#44202c" : "#20151b")
                            Image {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                anchors.topMargin: 4
                                width: 28
                                height: 28
                                source: Qt.resolvedUrl("icons/apps.png")
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 5
                                width: parent.width - 4
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: "APPS"
                                color: shell.cream
                                font.family: "monospace"
                                font.pixelSize: 9
                                font.bold: true
                                font.letterSpacing: 0.6
                            }
                            MouseArea {
                                id: appsHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    dockWindow.launcherOpen = !dockWindow.launcherOpen;
                                    dockWindow.revealed = true;
                                    dockWindow.notice = "";
                                    hideDelay.stop();
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: allAppsPanel
                    visible: dockWindow.launcherOpen
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: dockBody.top
                    anchors.bottomMargin: 10
                    width: 550
                    height: 344
                    radius: 16
                    color: "#f4110d12"
                    border.width: 1
                    border.color: "#9f3048"

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        height: 3
                        radius: 2
                        color: shell.crimson
                    }
                    Text {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: 17
                        text: "ARASAKA // APPLICATION INDEX"
                        color: shell.crimson
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 13
                    }
                    Text {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 17
                        text: "SCROLL TO BROWSE"
                        color: shell.muted
                        font.family: "monospace"
                        font.pixelSize: 10
                    }
                    Rectangle {
                        id: separator
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        anchors.top: parent.top
                        anchors.topMargin: 42
                        height: 1
                        color: "#633040"
                    }
                    GridView {
                        id: appGrid
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: separator.bottom
                        anchors.bottom: footer.top
                        anchors.margins: 12
                        clip: true
                        cellWidth: 130
                        cellHeight: 84
                        model: DesktopEntries.applications
                        boundsBehavior: Flickable.StopAtBounds
                        delegate: Rectangle {
                            id: appTile
                            required property var modelData
                            width: 121
                            height: 77
                            radius: 10
                            color: tileHover.containsMouse ? "#56303d" : "#261820"
                            border.width: tileHover.containsMouse ? 1 : 0
                            border.color: shell.crimson
                            Column {
                                anchors.centerIn: parent
                                spacing: 6
                                IconImage {
                                    implicitSize: 30
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    source: appTile.modelData.icon
                                        ? Quickshell.iconPath(appTile.modelData.icon)
                                        : Quickshell.iconPath("application-x-executable")
                                }
                                Text {
                                    width: 112
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    horizontalAlignment: Text.AlignHCenter
                                    text: appTile.modelData.name
                                    elide: Text.ElideRight
                                    color: shell.cream
                                    font.pixelSize: 10
                                }
                            }
                            MouseArea {
                                id: tileHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    appTile.modelData.execute();
                                    dockWindow.launcherOpen = false;
                                    dockWindow.revealed = false;
                                    dockWindow.notice = "";
                                }
                            }
                        }
                    }
                    Rectangle {
                        id: footer
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 12
                        height: 28
                        color: "transparent"
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: dockWindow.notice.length ? dockWindow.notice : "AUTHORIZED APPLICATIONS // CLICK TO LAUNCH"
                            color: dockWindow.notice.length ? shell.crimson : shell.muted
                            font.family: "monospace"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                            width: parent.width - 70
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: "CLOSE ×"
                            color: shell.cream
                            font.family: "monospace"
                            font.pixelSize: 10
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    dockWindow.launcherOpen = false;
                                    hideDelay.restart();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
