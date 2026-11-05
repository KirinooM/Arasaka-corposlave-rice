import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root
    property color bg: "#ec07080b"
    property color accent: "#d73146"
    property color fg: "#f3dde2"
    property color muted: "#9f868c"
    property string fullTagline: "HAVE A PRODUCTIVE DAY"
    property int typedChars: 0
    property bool startFade: false

    PanelWindow {
        id: splash
        WlrLayershell.layer: WlrLayer.Overlay
        anchors { top: true; left: true; right: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        Rectangle {
            id: overlay
            anchors.fill: parent
            color: root.bg
            opacity: root.startFade ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.InOutQuad } }

            Repeater {
                model: Math.ceil(parent.height / 6)
                delegate: Rectangle {
                    x: 0
                    y: index * 6
                    width: overlay.width
                    height: 1
                    color: index % 2 === 0 ? "#10ff3344" : "transparent"
                    opacity: 0.24
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.56, 980)
                height: Math.min(parent.height * 0.46, 420)
                radius: 18
                color: "#12000000"
                border.width: 1
                border.color: "#66d73146"

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 10
                    radius: 14
                    color: "transparent"
                    border.width: 1
                    border.color: "#26f08ca0"
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 18

                    Image {
                        id: logo
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: "arasaka-logo.png"
                        fillMode: Image.PreserveAspectFit
                        sourceSize.width: 420
                        width: Math.min(splash.width * 0.28, 360)
                        height: width * 0.42
                        smooth: true
                        opacity: root.startFade ? 0 : 1
                        Behavior on opacity { NumberAnimation { duration: 800; easing.type: Easing.InOutQuad } }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(logo.width * 1.24, 520)
                        height: 2
                        color: "#80d73146"
                        opacity: 0.85
                    }

                    Text {
                        id: tagline
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.fullTagline.slice(0, root.typedChars)
                        color: root.fg
                        font.family: "monospace"
                        font.bold: true
                        font.pixelSize: 24
                        font.letterSpacing: 2.3
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "CORPOSLAVE WORKSTATION"
                        color: root.muted
                        font.family: "monospace"
                        font.pixelSize: 12
                        font.letterSpacing: 1.8
                        opacity: 0.92
                    }
                }
            }
        }
    }

    Timer {
        interval: 1900
        running: true
        repeat: false
        onTriggered: typing.start()
    }

    Timer {
        id: typing
        interval: 58
        repeat: true
        onTriggered: {
            root.typedChars += 1;
            if (root.typedChars >= root.fullTagline.length) stop();
        }
    }

    Timer {
        interval: 3900
        running: true
        repeat: false
        onTriggered: root.startFade = true
    }

    Timer {
        interval: 5000
        running: true
        repeat: false
        onTriggered: Qt.quit()
    }
}
