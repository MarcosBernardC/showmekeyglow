import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 390
    height: 340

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
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8

            Row {
                width: parent.width

                Text {
                    text: "◈ SHOWMEKEYGLOW"
                    color: "#343B3A"
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }

                Item {
                    width: parent.width - 180
                    height: 1
                }

                Text {
                    text: "● CAPTURING"
                    color: "#527568"
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
            }

            Row {
                width: parent.width
                height: 48

                spacing: 0

                Repeater {
                    model: [
                        { name: "super", symbol: "⊞" },
                        { name: "shift", symbol: "⇧" },
                        { name: "alt", symbol: "⌥" },
                        { name: "altgr", symbol: "⎇" }
                    ]

                    delegate: Item {
                        required property var modelData

                        width: parent.width / 4
                        height: 48

                        Text {
                            anchors.centerIn: parent

                            text: modelData.symbol
                            font.pixelSize: 36
                            font.weight: Font.Medium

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
            }

            Text {
                width: parent.width
                height: 36

                text: bridge.outputSymbol || "·"

                color: "#343B3A"
                font.pixelSize: 27
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#C8C9C1"
            }

            Row {
                width: parent.width
                height: 18

                Text {
                    text: "RECENT EVENTS"
                    color: "#626B69"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }

                Item {
                    width: parent.width - 110
                    height: 1
                }

                Text {
                    text: "LAST 5"
                    color: "#92999B"
                    font.pixelSize: 9
                }
            }

            Item {
                width: parent.width
                height: 120

                ListView {
                    id: eventList

                    anchors.fill: parent
                    clip: true
                    spacing: 3

                    model: bridge.recentEvents

                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width: eventList.width
                        height: 21

                        radius: 5
                        color: index % 2 === 0
                               ? "#EAE8E0"
                               : "transparent"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 6

                            Text {
                                width: 185
                                height: parent.height

                                text: modelData.combination
                                color: "#343B3A"
                                font.pixelSize: 10
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            Text {
                                width: 35
                                height: parent.height

                                text: modelData.final_symbol || "·"
                                color: "#477D91"
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Text {
                                width: 75
                                height: parent.height

                                text: modelData.state
                                color: modelData.state === "PRESSED"
                                       ? "#527568"
                                       : "#92999B"

                                font.pixelSize: 9
                                font.weight: Font.DemiBold

                                verticalAlignment: Text.AlignVCenter
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent

                    visible: bridge.recentEvents.length === 0
                    text: "Waiting for keyboard input..."

                    color: "#92999B"
                    font.pixelSize: 11
                }
            }
        }
    }
}
