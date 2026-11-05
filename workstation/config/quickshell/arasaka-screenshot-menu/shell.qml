import QtQuick
import Quickshell

ShellRoot {
    id: root

    function choose(choice) {
        // The screenshot helper creates this path in the user's private runtime directory.
        Quickshell.execDetached(["/bin/sh", "-c", "printf '%s' '" + choice + "' > \"$ARASAKA_CAPTURE_REPLY\""])
    }

    PanelWindow {
        id: panel
        anchors { top: true; right: true }
        margins { top: 48; right: 24 }
        implicitWidth: 414
        implicitHeight: 150
        exclusiveZone: 0
        aboveWindows: true
        focusable: true
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 13
            color: "#170C12"
            border.width: 1
            border.color: "#A62C45"

            Column {
                anchors.fill: parent
                anchors.margins: 17
                spacing: 13

                Row {
                    spacing: 8
                    Text {
                        text: "ARASAKA // SCREEN CAPTURE"
                        color: "#FF5875"
                        font.family: "monospace"
                        font.pixelSize: 15
                        font.bold: true
                    }
                }

                Text {
                    text: "Captured to clipboard. Keep a file?"
                    color: "#C8B3BB"
                    font.pixelSize: 12
                }

                Row {
                    spacing: 12

                    Rectangle {
                        width: 182
                        height: 42
                        radius: 7
                        color: saveArea.containsMouse ? "#D53855" : "#AA243D"
                        border.color: "#FF7088"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "SAVE IMAGE"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#FFFFFF"
                        }
                        MouseArea {
                            id: saveArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.choose("save")
                        }
                    }

                    Rectangle {
                        width: 182
                        height: 42
                        radius: 7
                        color: discardArea.containsMouse ? "#47303A" : "#2A2027"
                        border.color: "#704352"
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: "DISCARD FILE"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#ECD7DF"
                        }
                        MouseArea {
                            id: discardArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.choose("discard")
                        }
                    }
                }
            }
        }
    }
}
