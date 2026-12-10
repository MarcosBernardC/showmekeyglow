
import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 380
    height: 350

    visible: true
    color: "transparent"

    flags: Qt.Tool |
           Qt.FramelessWindowHint |
           Qt.WindowStaysOnTopHint

    // TYPOGRAPHY
    readonly property int fontSmall: 11
    readonly property int fontBody: 14
    readonly property int fontHistory: 14
    readonly property int fontOutput: 27

    // CARBON ACADEMIA DARK
    readonly property color backgroundColor: "#171B1C"
    readonly property color textPrimary: "#E1E8E3"
    readonly property color textSecondary: "#929E99"
    readonly property color accent: "#8FB8C8"
    readonly property color accentActive: "#A7C4B5"
    readonly property color surfaceAlt: "#222A29"
    readonly property color borderColor: "#394342"
    readonly property color dividerColor: "#303938"
    readonly property color headerColor: "#A7C4B5"

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: root.backgroundColor
        border.width: 1
        border.color: root.borderColor

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 8

            // SPECIAL KEYS
            Item {
                width: parent.width
                height: 48

                Row {
                    anchors.centerIn: parent
                    spacing: 25

                    Repeater {
                        model: [
                            { name: "super", symbol: "❖" },
                            { name: "shift", symbol: "⇧" },
                            { name: "alt", symbol: "⌥" },
                            { name: "altgr", symbol: "⎇" }
                        ]

                        delegate: Text {
                            required property var modelData

                            width: 46
                            height: 48
                            text: modelData.symbol

                            font.pixelSize: modelData.name === "super" ? 32 : 35
                            font.weight: Font.Medium
                            font.family: "sans-serif"

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            property bool active: bridge &&
                                bridge.activeModifiers[modelData.name]

                            color: active
                                   ? root.accentActive
                                   : root.textSecondary

                            // INDIVIDUAL SCALE
                            scale: modelData.name === "shift"
                                   ? 1.0
                                   : (active ? (
                                       modelData.name === "super" ? 1.25 :
                                       modelData.name === "alt" ? 1.16 :
                                       modelData.name === "altgr" ? 1.20 : 1.0
                                   ) : 1.0)

                            // INDIVIDUAL ROTATION
                            rotation: {
                                if (!active) return 0
                                if (modelData.name === "super") return 45
                                if (modelData.name === "alt") return 12
                                return 0
                            }

                            // INDIVIDUAL MOVEMENT
                            y: {
                                if (!active) return 0
                                if (modelData.name === "altgr") return -2
                                return 0
                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: 140
                                }
                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 220
                                    easing.type: Easing.OutBack
                                }
                            }

                            Behavior on rotation {
                                NumberAnimation {
                                    duration: 220
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on y {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutBack
                                }
                            }
                        }
                    }
                }
            }

            // CURRENT OUTPUT
            Text {
                width: parent.width
                height: 38

                text: bridge ? (bridge.outputSymbol || "·") : "·"

                color: root.textPrimary
                font.pixelSize: root.fontOutput
                font.weight: Font.DemiBold

                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            // DIVIDER
            Rectangle {
                width: parent.width
                height: 1
                color: root.dividerColor
            }

            // HISTORY HEADER
            Row {
                width: parent.width
                height: 23

                Text {
                    text: "RECENT EVENTS"
                    color: root.headerColor
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    width: parent.width - 125
                    height: 1
                }

                Text {
                    text: "LAST 5"
                    color: root.textSecondary
                    font.pixelSize: root.fontSmall
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // EVENT HISTORY
            Item {
                width: parent.width
                height: 165

                Column {
                    anchors.fill: parent
                    spacing: 3

                    // COLUMN HEADERS
                    Row {
                        width: parent.width
                        height: 20

                        Text {
                            width: 175
                            text: "COMBINATION"
                            color: root.textSecondary
                            font.pixelSize: root.fontSmall
                            font.weight: Font.Bold
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            width: 60
                            text: "KEY"
                            color: root.accent
                            font.pixelSize: root.fontSmall
                            font.weight: Font.Black
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        Text {
                            width: 85
                            text: "STATE"
                            color: root.textSecondary
                            font.pixelSize: root.fontSmall
                            font.weight: Font.Bold
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    // TABLE RULE
                    Rectangle {
                        width: parent.width
                        height: 1
                        color: root.borderColor
                    }

                    // EVENT LIST
                    ListView {
                        id: eventList

                        width: parent.width
                        height: parent.height - 27
                        clip: true
                        spacing: 3

                        model: bridge ? bridge.recentEvents : []
                        visible: bridge && bridge.recentEvents.length > 0

                        delegate: Rectangle {
                            required property var modelData
                            required property int index

                            width: eventList.width
                            height: 26
                            radius: 3

                            color: index % 2 === 0
                                   ? root.surfaceAlt : "transparent"

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6

                                Text {
                                    width: 175
                                    height: parent.height
                                    text: modelData.combination
                                    color: root.textPrimary
                                    font.pixelSize: root.fontHistory
                                    font.weight: Font.Medium
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: 60
                                    height: parent.height
                                    text: modelData.final_symbol || "·"
                                    color: root.accent
                                    font.pixelSize: 19
                                    font.weight: Font.Black
                                    verticalAlignment: Text.AlignVCenter
                                    horizontalAlignment: Text.AlignHCenter
                                }

                                Text {
                                    width: 85
                                    height: parent.height
                                    text: modelData.state
                                    color: modelData.state === "PRESSED"
                                           ? root.accentActive
                                           : root.textSecondary
                                    font.pixelSize: root.fontBody
                                    font.weight: Font.DemiBold
                                    verticalAlignment: Text.AlignVCenter
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }
                        }
                    }
                }

                // EMPTY STATE
                Text {
                    anchors.centerIn: parent
                    visible: !bridge || bridge.recentEvents.length === 0
                    text: "Waiting for keyboard input..."
                    color: root.textSecondary
                    font.pixelSize: root.fontBody
                }
            }
        }

        // WINDOW SIZE DEBUG
        Text {
            anchors {
                right: parent.right
                bottom: parent.bottom
                rightMargin: 12
                bottomMargin: 7
            }

            text: `${root.width} × ${root.height}`
            color: root.textSecondary
            font.pixelSize: 9
            font.family: "monospace"
        }
    }
}
