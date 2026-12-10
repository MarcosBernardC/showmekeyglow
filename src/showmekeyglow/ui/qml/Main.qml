import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 956
    height: 516
    minimumWidth: 760
    minimumHeight: 440

    visible: true
    color: "transparent"

    flags: Qt.Tool |
           Qt.FramelessWindowHint |
           Qt.WindowStaysOnTopHint

    readonly property color bg: "#101619"
    readonly property color panel: "#172125"
    readonly property color panelAlt: "#1D292D"
    readonly property color border: "#2B3A3F"
    readonly property color primary: "#E8F0F0"
    readonly property color secondary: "#829397"
    readonly property color muted: "#53656A"
    readonly property color accent: "#62D6C5"
    readonly property color accentSoft: "#244B49"
    readonly property color blue: "#82B8D8"

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: root.bg
        border.width: 1
        border.color: root.border
        clip: true

        Rectangle {
            width: 360
            height: 260
            radius: 180
            x: -150
            y: -150
            opacity: 0.08
            color: root.accent
        }

        Column {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 17

            // HEADER
            Row {
                width: parent.width
                height: 46
                spacing: 12

                Rectangle {
                    width: 42
                    height: 42
                    radius: 12
                    color: root.accentSoft
                    border.color: "#386A64"

                    Text {
                        anchors.centerIn: parent
                        text: "⌨"
                        font.pixelSize: 23
                        color: root.accent
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        text: "SHOW ME KEY"
                        color: root.primary
                        font.pixelSize: 15
                        font.weight: Font.Bold
                        font.letterSpacing: 1.5
                    }

                    Text {
                        text: "KEYBOARD EVENT MONITOR"
                        color: root.secondary
                        font.pixelSize: 9
                        font.weight: Font.Medium
                        font.letterSpacing: 1.7
                    }
                }

		Item {
		    width: 1
		    height: 1
		}

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 83
                    height: 27
                    radius: 14
                    color: "#193B35"
                    border.color: "#285A4F"

                    Row {
                        anchors.centerIn: parent
                        spacing: 7

                        Rectangle {
                            width: 7
                            height: 7
                            radius: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.accent

                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation {
                                    to: 0.35
                                    duration: 850
                                }
                                NumberAnimation {
                                    to: 1
                                    duration: 850
                                }
                            }
                        }

                        Text {
                            text: "LIVE"
                            color: root.accent
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                        }
                    }
                }
            }

            // MAIN CONTENT
            Row {
                width: parent.width
                height: parent.height - 63
                spacing: 16

                // LEFT: LIVE KEY DISPLAY
                Rectangle {
                    width: 330
                    height: parent.height
                    radius: 15
                    color: root.panel
                    border.color: root.border

                    Column {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 13

                        Text {
                            text: "LIVE INPUT"
                            color: root.secondary
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 1.8
                        }

                        Rectangle {
                            width: parent.width
                            height: 175
                            radius: 12
                            color: "#111A1D"
                            border.color: "#2A3B40"

                            Column {
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "CURRENT KEY"
                                    color: root.muted
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                    font.letterSpacing: 2
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: bridge
                                          ? (bridge.outputSymbol || "·")
                                          : "·"
                                    color: root.primary
                                    font.pixelSize: 68
                                    font.weight: Font.DemiBold
                                    font.family: "sans-serif"
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Awaiting keyboard input"
                                    color: root.secondary
                                    font.pixelSize: 11
                                }
                            }
                        }

                        Text {
                            text: "MODIFIERS"
                            color: root.secondary
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 1.8
                        }

                        Row {
                            width: parent.width
                            height: 83
                            spacing: 7

                            Repeater {
                                model: [
                                    { name: "super", symbol: "◆", label: "SUPER" },
                                    { name: "shift", symbol: "⇧", label: "SHIFT" },
                                    { name: "alt", symbol: "⌥", label: "ALT" },
                                    { name: "altgr", symbol: "⎇", label: "ALT GR" }
                                ]

                                delegate: Rectangle {
                                    required property var modelData

                                    width: (parent.width - 21) / 4
                                    height: 78
                                    radius: 9

                                    property bool active: bridge &&
                                        bridge.activeModifiers[modelData.name]

                                    color: active
                                           ? "#203C39"
                                           : root.panelAlt

                                    border.color: active
                                                  ? "#427F73"
                                                  : root.border

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.symbol
                                            color: active
                                                   ? root.accent
                                                   : root.secondary
                                            font.pixelSize: 25
                                            font.weight: Font.Medium

                                            scale: active ? 1.12 : 1

                                            Behavior on scale {
                                                NumberAnimation {
                                                    duration: 180
                                                    easing.type: Easing.OutBack
                                                }
                                            }
                                        }

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.label
                                            color: active
                                                   ? root.accent
                                                   : root.muted
                                            font.pixelSize: 8
                                            font.weight: Font.Bold
                                            font.letterSpacing: 0.7
                                        }
                                    }

                                    Behavior on color {
                                        ColorAnimation { duration: 150 }
                                    }
                                }
                            }
                        }

                        Item {
                            width: 1
                            height: 1
                        }
                    }
                }

                // RIGHT: EVENT HISTORY
                Rectangle {
                    width: parent.width - 346
                    height: parent.height
                    radius: 15
                    color: root.panel
                    border.color: root.border

                    Column {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 12

                        Row {
                            width: parent.width
                            height: 28

                            Column {
                                spacing: 3

                                Text {
                                    text: "EVENT HISTORY"
                                    color: root.primary
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.8
                                }

                                Text {
                                    text: "Recent keyboard activity"
                                    color: root.secondary
                                    font.pixelSize: 10
                                }
                            }

                            Item {
                                width: parent.width - 180
                                height: 1
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "LAST 5 EVENTS"
                                color: root.accent
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.letterSpacing: 1
                            }
                        }

                        // TABLE HEADER
                        Rectangle {
                            width: parent.width
                            height: 32
                            radius: 6
                            color: root.panelAlt

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                Text {
                                    width: parent.width * 0.48
                                    text: "COMBINATION"
                                    color: root.secondary
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Text {
                                    width: parent.width * 0.20
                                    text: "KEY"
                                    color: root.secondary
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                Text {
                                    width: parent.width * 0.32
                                    text: "STATE"
                                    color: root.secondary
                                    font.pixelSize: 9
                                    font.weight: Font.Bold
                                    horizontalAlignment: Text.AlignRight
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }

                        // EVENTS
                        Item {
                            width: parent.width
                            height: parent.height - 85

                            ListView {
                                id: eventList
                                anchors.fill: parent
                                clip: true
                                spacing: 5

                                model: bridge ? bridge.recentEvents : []

                                delegate: Rectangle {
                                    required property var modelData
                                    required property int index

                                    width: eventList.width
                                    height: 47
                                    radius: 8

                                    color: index === 0
                                           ? "#203532"
                                           : root.panelAlt

                                    border.color: index === 0
                                                  ? "#345B53"
                                                  : "transparent"

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12

                                        Text {
                                            width: parent.width * 0.48
                                            height: parent.height
                                            text: modelData.combination
                                            color: root.primary
                                            font.pixelSize: 12
                                            font.weight: Font.Medium
                                            verticalAlignment: Text.AlignVCenter
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            width: parent.width * 0.20
                                            height: parent.height
                                            text: modelData.final_symbol || "·"
                                            color: root.accent
                                            font.pixelSize: 20
                                            font.weight: Font.Bold
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }

                                        Item {
                                            width: parent.width * 0.32
                                            height: parent.height

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: modelData.state === "PRESSED"
                                                       ? 72 : 76
                                                height: 23
                                                radius: 6

                                                color: modelData.state === "PRESSED"
                                                       ? "#20463D"
                                                       : "#293337"

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.state
                                                    color: modelData.state === "PRESSED"
                                                           ? root.accent
                                                           : root.secondary
                                                    font.pixelSize: 9
                                                    font.weight: Font.Bold
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Column {
                                anchors.centerIn: parent
                                spacing: 9
                                visible: !bridge ||
                                         bridge.recentEvents.length === 0

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "⌨"
                                    color: root.muted
                                    font.pixelSize: 32
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Waiting for keyboard input"
                                    color: root.secondary
                                    font.pixelSize: 12
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Press any key to get started"
                                    color: root.muted
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
