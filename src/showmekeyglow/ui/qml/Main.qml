import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 340
    height: 270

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
            anchors.margins: 18
            spacing: 7

            // SPECIAL KEYS
            Item {
                width: parent.width
                height: 46

                Row {
                    anchors.centerIn: parent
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

                            width: 43
                            height: 46

                            text: modelData.symbol

                            font.pixelSize: 34
                            font.weight: Font.Medium
                            font.family: "sans-serif"

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            color: bridge && bridge.activeModifiers[modelData.name]
                                   ? "#527568"
                                   : "#92999B"

                            scale: bridge && bridge.activeModifiers[modelData.name] ? 1.12 : 1.0
                            Behavior on color {
                                ColorAnimation { duration: 140 }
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

            // CURRENT OUTPUT
            Text {
                width: parent.width
                height: 34

                text: bridge ? (bridge.outputSymbol || "·") : "·"

                color: "#343B3A"
                font.pixelSize: 25
                font.weight: Font.DemiBold

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            // DIVIDER
            Rectangle {
                width: parent.width
                height: 1
                color: "#D8D6CE"
            }

            // HISTORY HEADER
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
                    font.weight: Font.Medium
                }
            }

            // EVENT HISTORY
            Item {
                width: parent.width
                height: 93

                ListView {
                    id: eventList

                    anchors.fill: parent
                    clip: true
                    spacing: 2

                    model: bridge ? bridge.recentEvents : []
                    visible: bridge && bridge.recentEvents.length > 0
                    
                    delegate: Rectangle {
                        required property var modelData
                        required property int index

                        width: eventList.width
                        height: 17

                        radius: 4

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

                    visible: !bridge || bridge.recentEvents.length === 0

                    text: "Waiting for keyboard input..."

                    color: "#92999B"
                    font.pixelSize: 10
                }
            }
        }

        // WINDOW SIZE DEBUG
        Text {
            id: windowSize

            anchors {
                right: parent.right
                bottom: parent.bottom
                rightMargin: 12
                bottomMargin: 7
            }

            text: `${root.width} × ${root.height}`

            color: "#92999B"
            font.pixelSize: 9
            font.family: "monospace"
        }
    }
}
