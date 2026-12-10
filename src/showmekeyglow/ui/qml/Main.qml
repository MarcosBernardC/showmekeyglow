import QtQuick
import QtQuick.Window

Window {
    id: root

    width: 476
    height: 126

    minimumWidth: 476
    maximumWidth: 476
    minimumHeight: 126
    maximumHeight: 126

    visible: true
    color: root.backgroundColor
    flags: Qt.Window

    readonly property color backgroundColor: "#171B1C"
    readonly property color surfaceColor: "#202827"
    readonly property color borderColor: "#35413F"
    readonly property color textPrimary: "#E7EEEA"
    readonly property color textSecondary: "#84938D"
    readonly property color accent: "#91C7B2"
    readonly property color accentDim: "#587D70"

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: root.backgroundColor
        border.width: 1
        border.color: root.borderColor
        clip: true

        // SUBTLE TOP ACCENT
        Rectangle {
            width: 76
            height: 2
            radius: 1
            color: root.accent
            opacity: 0.75

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.leftMargin: 22
        }

        // MAIN LAYOUT
        Row {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            anchors.topMargin: 12
            anchors.bottomMargin: 12
            spacing: 14

            // MODIFIERS
            Item {
                width: 194
                height: parent.height

                Column {
                    anchors.centerIn: parent
                    spacing: 9

                    Text {
                        width: parent.width
                        text: "MODIFIERS"

                        color: root.textSecondary
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        font.letterSpacing: 1.7

                        horizontalAlignment: Text.AlignHCenter
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        height: 42
                        spacing: 7

                        Repeater {
                            model: [
                                { name: "super", symbol: "❖" },
                                { name: "shift", symbol: "⇧" },
                                { name: "alt", symbol: "⌥" },
                                { name: "altgr", symbol: "⎇" }
                            ]

                            delegate: Rectangle {
                                id: modifierDelegate

                                required property var modelData

                                width: 42
                                height: 42
                                radius: 10

                                property bool active: bridge
                                    ? !!bridge.activeModifiers[modelData.name]
                                    : false

                                color: active
                                    ? "#293D36"
                                    : root.surfaceColor

                                border.width: 1
                                border.color: active
                                    ? root.accentDim
                                    : "#303A38"

                                Text {
                                    anchors.centerIn: parent

                                    text: modifierDelegate.modelData.symbol

                                    color: modifierDelegate.active
                                        ? root.accent
                                        : root.textSecondary

                                    font.pixelSize: modifierDelegate.modelData.name === "super"
                                        ? 23 : 25

                                    font.weight: Font.Medium

                                    scale: modifierDelegate.active
                                        ? 1.12 : 1.0

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 140
                                        }
                                    }

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: 180
                                            easing.type: Easing.OutBack
                                        }
                                    }
                                }

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 140
                                    }
                                }

                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: 140
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // DIVIDER
            Rectangle {
                width: 1
                height: 58

                anchors.verticalCenter: parent.verticalCenter

                color: root.borderColor
            }

            // LIVE OUTPUT
            Item {
                width: parent.width - 237
                height: parent.height

                Column {
                    anchors.centerIn: parent
                    width: parent.width
                    spacing: 5

                    Text {
                        width: parent.width
                        text: "LIVE OUTPUT"

                        color: root.accent
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        font.letterSpacing: 1.7

                        horizontalAlignment: Text.AlignHCenter
                    }

                    Text {
                        width: parent.width
                        height: 46

                        text: bridge
                            ? (bridge.outputSymbol || "·")
                            : "·"

                        color: root.textPrimary

                        font.pixelSize: 36
                        font.weight: Font.DemiBold
                        font.family: "sans-serif"

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter

                        elide: Text.ElideRight

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }
                    }
                }
            }
        }

        // WINDOW DIMENSIONS
        Text {
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            anchors.rightMargin: 12
            anchors.bottomMargin: 6

            text: `${root.width} × ${root.height}`

            color: root.textSecondary
            opacity: 0.65

            font.pixelSize: 9
            font.family: "monospace"
        }
    }
}
