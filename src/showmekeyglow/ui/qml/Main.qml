import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 340
    height: 132

    visible: true
    color: "transparent"

    flags: Qt.Tool |
           Qt.FramelessWindowHint |
           Qt.WindowStaysOnTopHint

    Rectangle {
        anchors.fill: parent

        radius: 20
        color: "#F2F0E8"

        border.width: 1
        border.color: "#C8C9C1"

        Column {
            anchors.centerIn: parent
            spacing: 8

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 22

                Repeater {
                    model: [
                        { name: "super", symbol: "⊞" },
                        { name: "shift", symbol: "⇧" },
                        { name: "alt", symbol: "⌥" },
                        { name: "altgr", symbol: "⎇" }
                    ]

                    delegate: Text {
                        required property var modelData

                        text: modelData.symbol

                        font.pixelSize: 42
                        font.weight: Font.Medium
                        font.family: "sans-serif"

                        color: bridge.activeModifiers[modelData.name]
                               ? "#527568"
                               : "#C8C9C1"

                        scale: bridge.activeModifiers[modelData.name]
                               ? 1.12
                               : 1.0

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }

                        Behavior on scale {
                            NumberAnimation {
                                duration: 140
                                easing.type: Easing.OutCubic
                            }
                        }
                    }
                }
            }

            Text {
                width: 300
                height: 28

                text: bridge.outputSymbol || " "

                color: "#343B3A"
                font.pixelSize: 23
                font.weight: Font.DemiBold

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
